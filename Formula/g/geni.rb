class Geni < Formula
  desc "Standalone database migration tool"
  homepage "https://github.com/emilpriver/geni"
  url "https://github.com/emilpriver/geni/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "c73c51ead2621fc90aa27a7f845caba81713290933f559fe14df94aa45f03e17"
  license "MIT"

  bottle do
    manifest_sha256 "e241dc2587588c7269d101642f177c26bf053b33ad28549332e73cd9d6766d6e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d959c39c91aeed5d58f9ca43beef05cdd864c2ab432eef7e12d6ea1c115fcd24"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24579cc0f9fb6861ef2cd1ba1d9312c5773bb1e7527c111a2cdc83bce4174fca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "62f27049d32f3a36b70102fa969609fc1d549f64bd4b00b2dc9efb0f6d26a062"
    sha256 cellar: :any,                 arm64_linux:       "9335aebb0367ba20bb0ee2e04483ea5336796b8bcec293987488b1c095247946"
    sha256 cellar: :any,                 x86_64_linux:      "2a285950c18c06f4c290fbdb59c0600fe9dfa7df92bf80aa113ff875c5017108"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["DATABASE_URL"] = "sqlite3://test.sqlite"
    system bin/"geni", "create"
    assert_path_exists testpath/"test.sqlite", "failed to create test.sqlite"
    assert_match version.to_s, shell_output("#{bin}/geni --version")
  end
end
