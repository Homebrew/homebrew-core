class WpCli < Formula
  desc "Command-line interface for WordPress"
  homepage "https://wp-cli.org/"
  url "https://github.com/wp-cli/wp-cli/releases/download/v3.0.1/wp-cli-3.0.1.phar"
  sha256 "9fa301a5a49818abc77f5a0c70656978487cefc53150c1abc3ac2562d733a161"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "de31589294df99ebe1cb7c11a2cc4b9f700a93e89c65963f1e741d1d35d202d6"
    sha256 cellar: :any_skip_relocation, all: "37acd778f7b188c1b33fa4db5c0595697277205a6abfda5b12215d27b37d96e6"
  end

  depends_on "php"

  # Keg-relocation breaks the formula when it replaces `/usr/local` with a non-default prefix
  on_macos do
    on_intel do
      pour_bottle? only_if: :default_prefix
    end
  end

  allow_network_access! :test

  def install
    bin.install "wp-cli-#{version}.phar" => "wp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wp --version")

    # workaround to fix memory exhaustion error
    # see https://make.wordpress.org/cli/handbook/guides/common-issues/#php-fatal-error-allowed-memory-size-of-999999-bytes-exhausted-tried-to-allocate-99-bytes
    output = shell_output("php -d memory_limit=512M #{bin}/wp core download --path=wptest")
    assert_match "Success: WordPress downloaded.", output
  end
end
