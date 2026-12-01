# Microfrontends (`features/`)

Cada pasta aqui é um **microfrontend**: um pacote Dart independente que
representa um *bounded context* do domínio (DDD), por exemplo catálogo,
carrinho, checkout ou autenticação. Ele tem as próprias camadas, rotas,
dependências e testes, e se pluga ao app shell através de um único contrato:
`FeatureModule` (definido em `packages/core`).

```
features/
└── catalog/                       ← pacote `feature_catalog`
    ├── pubspec.yaml               ← resolution: workspace
    ├── build.yaml                 ← opções do json_serializable (se usar)
    ├── lib/
    │   ├── feature_catalog.dart   ← API PÚBLICA: exporta só o módulo e as rotas
    │   └── src/
    │       ├── catalog_module.dart    ← DI + rotas + item de navegação
    │       ├── catalog_routes.dart    ← constantes de caminho (/catalogo, /catalogo/:id)
    │       ├── domain/                ← regras de negócio puras (sem Flutter/Dio/JSON)
    │       │   ├── entities/          ← Entidades e Value Objects (Equatable, imutáveis)
    │       │   ├── repositories/      ← contratos (abstract interface class)
    │       │   └── usecases/          ← um caso de uso por classe (UseCase<R, Params>)
    │       ├── data/                  ← infraestrutura
    │       │   ├── models/            ← DTOs/contratos JSON (@JsonSerializable) + toEntity()
    │       │   ├── datasources/       ← chamadas HTTP com Dio (lançam exceções)
    │       │   └── repositories/      ← implementações; convertem exceções em Either via safeCall
    │       └── presentation/
    │           ├── cubits/            ← Cubit/BLoC + estados sealed + Equatable
    │           ├── pages/             ← Page (cria o Cubit via DI) + View (UI pura)
    │           └── widgets/           ← widgets específicos da feature
    └── test/                      ← espelha a estrutura de lib/src
```

## Regra de dependência (Clean Architecture)

```
presentation ──► domain ◄── data
```

- **domain** não importa nada de `data` nem de `presentation`, nem Flutter,
  Dio ou JSON. Só importa `shopflow_core` (Either, Failure, UseCase, Money…).
- **data** implementa os contratos de `domain` e é o único lugar que
  conhece Dio e o formato do JSON.
- **presentation** conversa apenas com casos de uso, nunca com repositórios
  ou data sources diretamente.

## Regras entre pacotes

| Pode depender de | `shopflow_core` | `shopflow_design_system` | outra feature |
|---|---|---|---|
| Uma feature | ✅ | ✅ | ❌ |

- **Uma feature nunca importa outra.** A comunicação entre microfrontends é
  feita por navegação (rotas públicas, ex.: `CatalogRoutes.productDetail(id)`)
  ou por contratos compartilhados que morem em `packages/core`.
- **Nunca importe `package:feature_x/src/...`** de fora do pacote; o lint
  `implementation_imports` bloqueia. Consuma só o que `feature_x.dart` exporta.
- **UI apenas com o Design System:** use os tokens (`DsSpacing`, `DsRadius`,
  `DsColors`) e os componentes (`DsButton`, `DsProductCard`…). Se um
  componente reutilizável não existir, crie-o em `packages/design_system`.

## O contrato `FeatureModule`

```dart
final class CatalogModule extends FeatureModule {
  const CatalogModule();

  @override
  String get name => 'catalog';

  // Opcional: se definido, o módulo vira uma aba do shell (StatefulShellRoute).
  // Se for null, as rotas ficam fora do shell, em tela cheia (ex.: checkout).
  @override
  FeatureNavigation get navigation => const FeatureNavigation(
    label: 'Catálogo',
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront,
    initialLocation: CatalogRoutes.catalog,
  );

  @override
  void registerDependencies(GetIt di) {
    di
      ..registerLazySingleton<CatalogRemoteDataSource>(
        () => CatalogRemoteDataSourceImpl(di<Dio>()), // Dio vem do core
      )
      ..registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(di()))
      ..registerFactory(() => GetProducts(di()))
      ..registerFactory(() => ProductListCubit(di()));
  }

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: CatalogRoutes.catalog,
      builder: (_, _) => const ProductListPage(),
      routes: [
        GoRoute( // rota aninhada → /catalogo/:id
          path: ':id',
          builder: (_, state) => ProductDetailPage(
            productId: int.tryParse(state.pathParameters['id'] ?? ''),
          ),
        ),
      ],
    ),
  ];
}
```

### Ciclo de vida das dependências (get_it)

| Registro | Quando é criado | Quando é descartado | Use para |
|---|---|---|---|
| `registerLazySingleton` | no primeiro uso | no `reset()` do container | data sources, repositórios |
| `registerFactory` | a cada resolução | pelo dono (o `BlocProvider` chama `close()`) | casos de uso, Cubits/BLoCs |
| `DependencyScope` (core) | quando o widget monta | quando o widget desmonta (`dropScope`) | estado de um fluxo, ex.: checkout |

Evite `registerSingleton` (criação imediata) nas features: ele deixa o
startup mais lento e cria objetos que talvez nunca sejam usados.

## Padrões de código

- **Erros:** data sources lançam exceções; repositórios as envolvem com
  `safeCall(() async => ...)`, que devolve `Either<Failure, T>`. Os Cubits
  fazem `result.fold(...)`. Nenhuma exceção chega à UI.
- **Estados:** `sealed class XState extends Equatable`, com subclasses `final`.
  Listas em estados são envolvidas com `List.unmodifiable`. A UI usa
  `switch` exaustivo sobre o estado.
- **Page × View:** a `Page` cria o Cubit (`GetIt.instance<XCubit>()..load()`)
  e a `View` é UI pura, testada com `MockCubit`.
- **Contratos JSON:** `@JsonSerializable()` nos models + `toEntity()`. Rode
  `dart run build_runner build -d` dentro da feature e **commite os `*.g.dart`**.
  O CI verifica se eles estão atualizados.
- **Mocks:** classes que precisam ser mockadas (casos de uso, contratos) não
  podem ser `final`, porque o mocktail precisa implementá-las fora da
  biblioteca. Use `final class` em entidades, models, estados e implementações.

## Testes esperados

| Camada | O que testar | Ferramentas |
|---|---|---|
| domain | casos de uso e regras das entidades | `flutter_test`, `mocktail` |
| data | `fromJson`/`toJson` com fixtures reais; repositório convertendo exceções em `Failure` | `flutter_test`, `mocktail` |
| presentation | sequência de estados dos Cubits; Views para cada estado | `bloc_test`, `mocktail` |
| fluxo completo | jornada do usuário no app real | `patrol` (`patrol_test/` na raiz) |

## Passo a passo: criar um microfrontend

1. Crie a pasta `features/<nome>/` com a estrutura acima e o `pubspec.yaml`:

   ```yaml
   name: feature_<nome>
   publish_to: 'none'
   version: 0.1.0
   resolution: workspace

   environment:
     sdk: ^3.14.0

   dependencies:
     flutter:
       sdk: flutter
     material_ui: ^1.1.0
     shopflow_core:
       path: ../../packages/core
     shopflow_design_system:
       path: ../../packages/design_system

   dev_dependencies:
     flutter_test:
       sdk: flutter
   ```

2. Adicione as libs de que a feature precisa (as versões ficam alinhadas
   pelo workspace):

   ```bash
   cd features/<nome>
   flutter pub add dio flutter_bloc get_it go_router json_annotation
   flutter pub add dev:bloc_test dev:mocktail dev:build_runner dev:json_serializable
   ```

3. Na raiz, registre o pacote em `pubspec.yaml`, em `workspace:` e em
   `dependencies:` (`feature_<nome>: { path: features/<nome> }`), e rode
   `flutter pub get`.
4. Adicione o módulo em `lib/app/modules.dart`:
   `const appModules = [CatalogModule(), ...];`
5. Rode `bash tool/test_all.sh` (ou `.\tool\test_all.ps1`) e `flutter analyze`.
