# Prompt Otimizado para App Flutter "Wisher"

## Objetivo
Desenvolver um aplicativo Flutter chamado **Wisher** para gerenciar desejos/vontades pessoais com armazenamento local.

## Estrutura de Dados

### Modelo: Wish (Desejo)
- `id`: String (UUID)
- `title`: String (obrigatório)
- `description`: String (opcional)
- `deadline`: DateTime (opcional)
- `intensity`: int (1-10, obrigatório)
- `createdAt`: DateTime

### Modelo: AppSettings (Configurações)
- `maxWishesOnHome`: int (1-10, default: 3)
- `maxHighIntensityWishes`: int (limite de desejos com intensidade ≥ 8, default: 3)

## Telas

### 1. Home Screen
- **Funcionalidade**: Exibir os N desejos de maior intensidade (N definido em configurações)
- **Comportamento**: Sem cache - recalcular lista toda vez que a tela for acessada
- **Elementos**:
  - Lista ordenada por intensidade (decrescente)
  - Card para cada desejo mostrando: título, intensidade, data limite (se houver)
  - Botão para adicionar novo desejo
  - Botão para acessar configurações

### 2. Add/Edit Wish Screen
- **Campos**:
  - Título (TextField, obrigatório)
  - Descrição (TextField multilinha, opcional)
  - Data limite (DatePicker, opcional)
  - Intensidade (Slider ou NumberPicker, 1-10, obrigatório)
- **Validação antes de salvar**:
  - Se intensidade ≥ 8, verificar se não excede `maxHighIntensityWishes`
  - Mostrar erro/alerta se violação de regra
  - Permitir ao usuário ajustar a intensidade ou cancelar

### 3. Settings Screen
- **Configurações**:
  - Quantidade de desejos na Home (Slider/Dropdown, 1-10, default: 3)
  - Limite de desejos com intensidade alta ≥ 8 (Slider/Dropdown, default: 3)
- Salvar configurações no local storage

## Regras de Negócio

1. **Validação ao Cadastrar Desejo**:
   - Contar quantos desejos existentes têm intensidade ≥ 8
   - Se novo desejo tem intensidade ≥ 8 E já atingiu limite configurado → bloquear/alertar
   - Usuário deve reduzir intensidade ou excluir outro desejo de alta intensidade

2. **Home Sempre Atualizada**:
   - Implementar `initState()` ou similar para recarregar dados ao entrar na tela
   - Buscar desejos do storage, ordenar por intensidade, pegar top N

## Stack Tecnológico

### Armazenamento Local
- **Opções**: 
  - `shared_preferences` (para configurações simples)
  - `sqflite` (banco SQLite local, recomendado para lista de desejos)
  - `hive` (alternativa NoSQL rápida)

### Packages Sugeridos
```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path_provider: ^2.1.1
  intl: ^0.18.1  # formatação de datas
  uuid: ^4.2.1   # geração de IDs
  shared_preferences: ^2.2.2
```

### Arquitetura
- **Provider** ou **Bloc** para gerenciamento de estado
- Repository pattern para abstração do local storage
- Services para lógica de negócio (validações)

## Implementação Detalhada

### WishRepository
```dart
class WishRepository {
  Future<List<Wish>> getAllWishes();
  Future<void> addWish(Wish wish);
  Future<void> updateWish(Wish wish);
  Future<void> deleteWish(String id);
  Future<int> countHighIntensityWishes(); // intensidade >= 8
}
```

### SettingsRepository
```dart
class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
}
```

### ValidationService
```dart
class ValidationService {
  Future<bool> canAddHighIntensityWish() async {
    final settings = await settingsRepo.getSettings();
    final count = await wishRepo.countHighIntensityWishes();
    return count < settings.maxHighIntensityWishes;
  }
}
```

## Navegação
- `Navigator.push()` com callback para recarregar home após adicionar/editar
- Ou usar state management para notificar mudanças automaticamente

## UI/UX Considerações
- Feedback visual claro quando limite atingido
- Cores diferentes para intensidades (ex: vermelho para 8-10, amarelo 5-7, verde 1-4)
- Animações ao reordenar lista
- Confirmação antes de excluir desejos

## Fluxo de Validação (Pseudocódigo)
```
AO_SALVAR_DESEJO:
  SE intensidade >= 8:
    contador = contar_desejos_com_intensidade_alta()
    configuracao = buscar_limite_configurado()
    
    SE contador >= configuracao.maxHighIntensityWishes:
      MOSTRAR_ERRO("Limite de desejos de alta intensidade atingido")
      IMPEDIR_SALVAMENTO
    SENÃO:
      SALVAR_DESEJO
  SENÃO:
    SALVAR_DESEJO
```

## Requisitos Originais

### Telas
1. **Tela Home**: Mostra quantidade parametrizada de desejos de maior intensidade
2. **Tela de Cadastro**: Cadastro de desejos com título + descrição opcional + data limite opcional + intensidade (1-10)
3. **Tela de Configuração**: 
   - Quantos desejos aparecem na Home (1-10, default: 3)
   - Limite de desejos com intensidade ≥ 8 (default: 3)

### Regras de Negócio
- Validar novo desejo conforme configurações ao incluir
- Home sem cache - recalcular toda vez que for navegada
