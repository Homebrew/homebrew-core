class Pie < Formula
  desc "PHP Installer for Extensions"
  homepage "https://github.com/php/pie"
  url "https://github.com/php/pie/releases/download/1.6.3/pie.phar"
  sha256 "88292fa1406b4ded8922f30fc9413510691a143936fbb8733287bde02e41f40f"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "d1625eea6dd357a46d3d29ec4cd92705e76556d03543cdfb41c286f2a5ef595f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0a9f3b1d77eacb2adf2c71787e3dd36d2eebedfdee69b3620f186f4291413777"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a9f3b1d77eacb2adf2c71787e3dd36d2eebedfdee69b3620f186f4291413777"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a9f3b1d77eacb2adf2c71787e3dd36d2eebedfdee69b3620f186f4291413777"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "358528803cff1bd503d941c6f0132f1a4aab9c01ad63687b3524a8698786ba0e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "358528803cff1bd503d941c6f0132f1a4aab9c01ad63687b3524a8698786ba0e"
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
