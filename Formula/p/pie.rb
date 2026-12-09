class Pie < Formula
  desc "PHP Installer for Extensions"
  homepage "https://github.com/php/pie"
  url "https://github.com/php/pie/releases/download/1.6.3/pie.phar"
  sha256 "88292fa1406b4ded8922f30fc9413510691a143936fbb8733287bde02e41f40f"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "1e1618abdebaeb1411a97309e3f0bc6083b01c22e3a66ae65db643920b1ea3ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0f09c0e4cae57ffc482488566a01c1a169f481694153ce795674b57078dc87af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0f09c0e4cae57ffc482488566a01c1a169f481694153ce795674b57078dc87af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0f09c0e4cae57ffc482488566a01c1a169f481694153ce795674b57078dc87af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0e98bf951bb0545f05a63b7bd34e49df217671d165e45c198ddd8475e8c577c3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0e98bf951bb0545f05a63b7bd34e49df217671d165e45c198ddd8475e8c577c3"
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
