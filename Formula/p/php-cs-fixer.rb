class PhpCsFixer < Formula
  desc "Tool to automatically fix PHP coding standards issues"
  homepage "https://cs.symfony.com/"
  url "https://github.com/PHP-CS-Fixer/PHP-CS-Fixer/releases/download/v3.95.33/php-cs-fixer.phar"
  sha256 "b5250585d52f38ab769a53af0be737ae8723aaf67e2f195ebdbae8a086e7a5f0"
  license "MIT"

  bottle do
    manifest_sha256 "271edb558598af2de2d14e838f92d59a47428a9011e9ccc47ccbb66d2f09d33d"
    sha256 cellar: :any_skip_relocation, all: "4618a45c171e401bef8cd712156fbc906bfd3f4c8b92d8e38e5535f6442d3cf7"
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
