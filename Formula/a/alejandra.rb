class Alejandra < Formula
  desc "Command-line tool for formatting Nix Code"
  homepage "https://alejandra.kamadorueda.com/"
  url "https://github.com/kamadorueda/alejandra/archive/refs/tags/6.0.1.tar.gz"
  sha256 "48155e5056eac93d5c25f92ef9668f3334f52ddb49fb7d688f7b6f2155076a18"
  license "Unlicense"
  head "https://github.com/kamadorueda/alejandra.git", branch: "main"

  bottle do
    manifest_sha256 "0e97e3344740f8b13e2400a5adb75d80d71d6050286a84080e663da5369ebeef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6e56f654c9eefb740c4c612902cef9f7517c74608465bcd8c6d4325f0f1c7cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88f38a55fb398d1661e317a572418852ac0d08970084a4336ba9adc7435e1ccb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1fba73eefa2e1a323c4c6dae6425a929937119a5b03618ac8f49090768ec7206"
    sha256 cellar: :any,                 arm64_linux:       "df6d9d66c8916a3c29abd3c2e7999f25413885451aa4b7054072aa50c04bea12"
    sha256 cellar: :any,                 x86_64_linux:      "98a1ed0a7f0fcb79780b6d3dc22a4803d6d5bf510819035c128458a80fe702f9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "src/alejandra_cli")
  end

  test do
    assert_equal "Alejandra #{version}", shell_output("#{bin}/alejandra --version").chomp

    ENV["LC_ALL"] = "en_US.UTF-8"
    input_nix = "{description=\"Demo\";outputs={self}:{};}"
    output_nix = "{\n  description = \"Demo\";\n  outputs = {self}: {};\n}"

    (testpath/"alejandra_test.nix").write input_nix
    system bin/"alejandra", "alejandra_test.nix"
    assert_equal output_nix, (testpath/"alejandra_test.nix").read.strip
  end
end
