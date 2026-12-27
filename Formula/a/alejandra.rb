class Alejandra < Formula
  desc "Command-line tool for formatting Nix Code"
  homepage "https://alejandra.kamadorueda.com/"
  url "https://github.com/kamadorueda/alejandra/archive/refs/tags/6.1.0.tar.gz"
  sha256 "c3ccce8d17559228740e02d1bb3dd141bf9ac91fc2fb6c49bc969ec16b37ced6"
  license "Unlicense"
  head "https://github.com/kamadorueda/alejandra.git", branch: "main"

  bottle do
    manifest_sha256 "4bc030c75a853e39d3c8b8a470f4974a76123eecc4ff347564d758a68dfb2b5f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aeab656e85b2728c7e29c4cc49340cb96ff9131e262909ed115e5ec907b597fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c5a4f78938de0df641ed8077535ffbb40aa2e463aab0a6f2f6d1730d36be6291"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbbdd0b1123e1ba33593197573a74525ee49493e6d892604c41a7f6f76c76aaf"
    sha256 cellar: :any,                 arm64_linux:       "f3c30125e67f7eb94f5682d194baf8e21659df9ab52fb30e2d460723d77b2b4a"
    sha256 cellar: :any,                 x86_64_linux:      "4e1c7b10f511580bf6dbf252a466da4aab5675a5ad15f15529d0e26343bd57af"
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
