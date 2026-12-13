class Alejandra < Formula
  desc "Command-line tool for formatting Nix Code"
  homepage "https://alejandra.kamadorueda.com/"
  url "https://github.com/kamadorueda/alejandra/archive/refs/tags/5.0.0.tar.gz"
  sha256 "b143188c36517d2ef8b8e7911852396615aa9de017caaef9e609c0c82b44ffa1"
  license "Unlicense"
  head "https://github.com/kamadorueda/alejandra.git", branch: "main"

  bottle do
    manifest_sha256 "46588519afcff03e917a1fa3b0e9d4bce290cf3d07c219a4b9dee422ba386456"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59a0a4dfbefc94d469e8631691e0eb021a16c2129ca0cf01ebfbe49dd35c155f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc6be7d6d538d0b66760663b322e12db5fc3efd1dfbfcb0e66d9f89837c0157b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2759d7d57f268c012026cfb3ed074c37e41db5ade7322f820b34747441890af"
    sha256 cellar: :any,                 arm64_linux:       "b0b8d4f0aa99ac5ea74332928b4d0fb2f9683f4203282fab590db3ecc5a69044"
    sha256 cellar: :any,                 x86_64_linux:      "43e9ce56af65a4f0f22e9882ba177b1a6afa3d2a3503a36ab5504be472f0ce1c"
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
