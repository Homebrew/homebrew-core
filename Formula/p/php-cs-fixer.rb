class PhpCsFixer < Formula
  desc "Tool to automatically fix PHP coding standards issues"
  homepage "https://cs.symfony.com/"
  url "https://github.com/PHP-CS-Fixer/PHP-CS-Fixer/releases/download/v3.96.2/php-cs-fixer.phar"
  sha256 "acee56c9c4ccba8fec46ed4cda372390ea3e140aa009f501ca43ee93024b0f43"
  license "MIT"

  bottle do
    manifest_sha256 "72865014990696b828b85528b7e8c7e16689685a87ba89437791e8109598bf3d"
    sha256 cellar: :any_skip_relocation, all: "e1102b9d9e8bc067b621ef6a054d968ce728a0c19cf881eeec18cbb95d9aaee5"
  end

  # TODO: switch to unversioned php
  depends_on "php@8.5"

  deny_network_access!

  def install
    php_bin = dep("php").opt_bin
    libexec.install "php-cs-fixer.phar"

    (bin/"php-cs-fixer").write <<~PHP
      #!#{php_bin}/php
      <?php require '#{libexec}/php-cs-fixer.phar';
    PHP
  end

  test do
    (testpath/"composer.json").write <<~JSON
      {
        "require": {
          "php": ">=8.0"
        }
      }
    JSON
    (testpath/"test.php").write <<~PHP
      <?php $this->foo(   'homebrew rox'   );
    PHP
    (testpath/"correct_test.php").write <<~PHP
      <?php

      $this->foo('homebrew rox');
    PHP

    (testpath/".php-cs-fixer.dist.php").write <<~PHP
      <?php

      $finder = PhpCsFixer\\Finder::create()
          ->in(__DIR__);

      return (new PhpCsFixer\\Config())
          ->setRiskyAllowed(false)
          ->setRules([
              '@PSR12' => true,
          ])
          ->setFinder($finder);
    PHP

    system bin/"php-cs-fixer", "fix", "test.php"
    assert compare_file("test.php", "correct_test.php")
  end
end
