# 🌟 Wisher

**Wisher** é seu companheiro pessoal para gerenciar desejos e objetivos de forma organizada e visual.

![Flutter](https://img.shields.io/badge/Flutter-3.9.2+-02569B?style=flat&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=flat&logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Funcionalidades

- 🏆 **Ranking por Intensidade**: Sistema de medalhas (ouro, prata, bronze) para os top 3 desejos
- 🎯 **Prazos Personalizados**: Defina datas limite para seus objetivos
- ⚡ **Escala de Intensidade**: Classifique desejos de 1 a 10 com cores visuais
- 🌓 **Tema Claro/Escuro**: Interface adaptável ao seu estilo
- 🔒 **Privacidade Total**: Todos os dados armazenados localmente, sem coleta de informações
- 📊 **Controle de Alta Intensidade**: Limite configúravel para desejos prioritários
- 🎨 **Design Moderno**: Interface com gradientes, glassmorphism e elementos arredondados

## 📱 Capturas de Tela

*Em breve*

## 🚀 Tecnologias

- **Flutter**: Framework multiplataforma
- **SQLite**: Banco de dados local para persistência de desejos
- **SharedPreferences**: Armazenamento de configurações
- **Provider**: Gerenciamento de estado
- **Material 3**: Design system moderno

### Dependências Principais

```yaml
dependencies:
  sqflite: ^2.3.0
  path_provider: ^2.1.1
  shared_preferences: ^2.2.2
  intl: ^0.18.1
  uuid: ^4.2.1
  provider: ^6.1.1
  url_launcher: ^6.2.2
```

## 📥 Instalação

### Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.9.2 ou superior)
- Android Studio / Xcode (para desenvolvimento mobile)
- Dispositivo físico ou emulador configurado

### Passos

1. Clone o repositório:
```bash
git clone https://github.com/cheri-hub/wisher.git
cd wisher
```

2. Instale as dependências:
```bash
flutter pub get
```

3. Execute o aplicativo:
```bash
flutter run
```

## 🏗️ Arquitetura

O projeto segue uma arquitetura limpa e organizada:

```
lib/
├── main.dart                 # Ponto de entrada da aplicação
├── models/                   # Modelos de dados
│   ├── wish.dart
│   └── app_settings.dart
├── providers/                # Gerenciamento de estado
│   ├── wish_provider.dart
│   └── settings_provider.dart
├── repositories/             # Camada de acesso a dados
│   ├── wish_repository.dart
│   └── settings_repository.dart
├── services/                 # Lógica de negócio
│   └── validation_service.dart
└── screens/                  # Interfaces de usuário
    ├── splash_screen.dart
    ├── home_screen.dart
    ├── add_edit_wish_screen.dart
    └── settings_screen.dart
```

## 🎯 Como Usar

1. **Adicionar Desejo**: Toque no botão "+" flutuante
2. **Definir Intensidade**: Use o slider para classificar de 1 a 10
3. **Prazo (Opcional)**: Adicione uma data limite para seu objetivo
4. **Visualizar Ranking**: Os desejos são ordenados por intensidade na aba "Principal"
5. **Desejos Ocultos**: Quando exceder o limite configurado, desejos adicionais vão para a aba "Ocultos"
6. **Configurações**: Ajuste temas, limites e preferências

## ⚙️ Configurações

- **Número de Desejos na Home**: Defina quantos desejos aparecem na tela principal (1-10)
- **Limite de Alta Intensidade**: Controle quantos desejos com intensidade ≥ 8 podem existir simultaneamente
- **Tema**: Alterne entre modo claro e escuro

## 🛡️ Privacidade

**100% Privado**: Wisher não coleta, envia ou compartilha nenhum dado. Todas as informações são armazenadas localmente no seu dispositivo usando SQLite e SharedPreferences.

## 🤝 Contribuindo

Contribuições são bem-vindas! Sinta-se à vontade para:

1. Fazer um fork do projeto
2. Criar uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abrir um Pull Request

## 📝 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 👨‍💻 Autor

**cheri-hub**

- GitHub: [@cheri-hub](https://github.com/cheri-hub)

## 🙏 Agradecimentos

- Flutter Team pelo incrível framework
- Comunidade open source por inspiração e suporte

---

⭐ Se este projeto te ajudou, considere dar uma estrela!
