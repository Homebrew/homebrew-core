class PhpCodeSniffer < Formula
  desc "Check coding standards in PHP, JavaScript and CSS"
  homepage "https://github.com/PHPCSStandards/PHP_CodeSniffer"
  url "https://github.com/PHPCSStandards/PHP_CodeSniffer/releases/download/4.0.5/phpcs.phar"
  sha256 "62a6ee148ff820f40102d3d0b8ba1696541dd92a5d3ea1b075c455dc91553266"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e076aa71476d660b0439728ab6f111b2a74a7c5e15bdaa3965d8570ec0c869b9"
    sha256 cellar: :any_skip_relocation, all: "fa72fa3877fe1d982cb1ca9bfce91a1b5fc251bddc61f71832c8a7ef81421b58"
  end

  depends_on "php"

  resource "phpcbf.phar" do
    url "https://github.com/PHPCSStandards/PHP_CodeSniffer/releases/download/4.0.5/phpcbf.phar"
    sha256 "017e27fa6eae3f4e227069f6928483b5d56d349f625cc870a2ce16a572787cfa"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def install
    odie "phpcbf.phar resource needs to be updated" if version != resource("phpcbf.phar").version

    bin.install "phpcs.phar" => "phpcs"
    resource("phpcbf.phar").stage { bin.install "phpcbf.phar" => "phpcbf" }
  end

  test do
    (testpath/"test.php").write <<~PHP
      <?php
      /**
      * PHP version 5
      *
      * @category  Homebrew
      * @package   Homebrew_Test
      * @author    Homebrew <do.not@email.me>
      * @license   BSD Licence
      * @link      https://brew.sh/
      */
    PHP

    assert_match "FOUND 1 ERROR", shell_output("#{bin}/phpcs --runtime-set ignore_errors_on_exit true test.php")
    assert_match "1 ERROR WERE FIXED", shell_output("#{bin}/phpcbf test.php")
    system bin/"phpcs", "test.php"
  end
end
