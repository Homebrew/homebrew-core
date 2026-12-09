class Composer < Formula
  desc "Dependency Manager for PHP"
  homepage "https://getcomposer.org/"
  url "https://getcomposer.org/download/2.11.4/composer.phar"
  sha256 "564e8ef1c09f08d3e3244b652e61379ee5153a8ea014debce0490ac9f81ec8de"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://getcomposer.org/download/"
    regex(%r{href=.*?/v?(\d+(?:\.\d+)+)/composer\.phar}i)
  end

  bottle do
    manifest_sha256 "556e026c6c7066ef684f995a3a83bd64c074552dbf0084e1e6ee30d8504482bb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4db4f6b0c271b39c4ff487c9b8993215ecb8cc2e7073233c42790dce2825550"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4db4f6b0c271b39c4ff487c9b8993215ecb8cc2e7073233c42790dce2825550"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4db4f6b0c271b39c4ff487c9b8993215ecb8cc2e7073233c42790dce2825550"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "339e7ea275c625b4c2e07ea08ed4b8e34e5abc61ef01f3467406ed9ad595d734"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "339e7ea275c625b4c2e07ea08ed4b8e34e5abc61ef01f3467406ed9ad595d734"
  end

  depends_on "php"

  # Keg-relocation breaks the formula when it replaces the prefix with a non-default value
  on_macos do
    pour_bottle? only_if: :default_prefix
  end

  allow_network_access! :test

  def install
    bin.install "composer.phar" => "composer"
  end

  test do
    (testpath/"composer.json").write <<~JSON
      {
        "name": "homebrew/test",
        "authors": [
          {
            "name": "Homebrew"
          }
        ],
        "require": {
          "php": ">=5.3.4"
          },
        "autoload": {
          "psr-0": {
            "HelloWorld": "src/"
          }
        }
      }
    JSON

    (testpath/"src/HelloWorld/Greetings.php").write <<~PHP
      <?php

      namespace HelloWorld;

      class Greetings {
        public static function sayHelloWorld() {
          return 'HelloHomebrew';
        }
      }
    PHP

    (testpath/"tests/test.php").write <<~PHP
      <?php

      // Autoload files using the Composer autoloader.
      require_once __DIR__ . '/../vendor/autoload.php';

      use HelloWorld\\Greetings;

      echo Greetings::sayHelloWorld();
    PHP

    system bin/"composer", "install"
    assert_match(/^HelloHomebrew$/, shell_output("php tests/test.php"))
  end
end
