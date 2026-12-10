class Pie < Formula
  desc "PHP Installer for Extensions"
  homepage "https://github.com/php/pie"
  url "https://github.com/php/pie/releases/download/1.6.4/pie.phar"
  sha256 "16e87b4e3870dc3045690afaf0b6833dab4af23b418cebd121aedb96ffe1946d"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "542683ff4ab0ee625eab460999d6551d0252e2fa47a22325d7ea7180a8500ef8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d56af229172d7a481df65688d012f0e97d1ff1374b6bbcc01da9889c8919b47"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d56af229172d7a481df65688d012f0e97d1ff1374b6bbcc01da9889c8919b47"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6d56af229172d7a481df65688d012f0e97d1ff1374b6bbcc01da9889c8919b47"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "02acaf71e2e9ab1d4a1a949c03ea1e7b2b25ed8f0ccb412dbea08ab8acdbe959"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "02acaf71e2e9ab1d4a1a949c03ea1e7b2b25ed8f0ccb412dbea08ab8acdbe959"
  end

  depends_on "pkgconf" => :test
  depends_on "re2c" => :test
  depends_on "php@8.5"

  allow_network_access! :test

  def install
    # TODO: Switch to following when using unversioned `php`:
    # bin.install "pie.phar" => "pie"
    libexec.install "pie.phar" => "pie"
    (bin/"pie").write <<~PHP
      #!#{formula_opt_bin("php@8.5")}/php
      <?php require '#{libexec}/pie';
    PHP
    chmod "+x", bin/"pie"
    generate_completions_from_executable(bin/"pie", "completion")
  end

  test do
    system bin/"pie", "build", "apcu/apcu"
  end
end
