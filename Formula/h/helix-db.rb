class HelixDb < Formula
  desc "Open-source graph-vector database built from scratch in Rust"
  homepage "https://helix-db.com"
  url "https://github.com/HelixDB/helix-db/archive/refs/tags/v3.10.1.tar.gz"
  sha256 "e8e5a73eb4133000196a9dfb8f0d94f610e685d30bf48a62a82cd8e2a34f2d67"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c3b0575e1200af01d94628e0c09933401c1894479cc7a87a730fe3a28a132336"
    sha256 arm64_golden_gate: "5a52abe74f158ebe3bdcc1f890626b45493d2f1d82bb161a0a343d1e49fd42c9"
    sha256 arm64_tahoe:       "a05da0531aed09fe3c73e81d0b0035c2b6cd967b5f3c845a177bd4a7839b4840"
    sha256 arm64_sequoia:     "be1a6f13910e68325e04d5a371326b983f4d8f438eb2501695c690488bc038ff"
    sha256 arm64_linux:       "03f08719757e24b92e4902b72ad4b45fe2f9fd4bc31c5b8f8f0d08b70a4e9ef2"
    sha256 x86_64_linux:      "377ebebeb738779851ddf8d6dea1e4957c22791c230225e2de46f413ebf98b29"
  end

  depends_on "rust"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  test do
    project = testpath.to_s.split("/").last
    assert_match "Initialized #{project}", shell_output("#{bin}/helix init 2>&1")

    assert_path_exists testpath/"helix.toml"

    assert_match "Added test", shell_output("#{bin}/helix add local --name test 2>&1")
    assert_match "already exists in helix.toml", shell_output("#{bin}/helix add local --name test 2>&1", 1)

    assert_match "helix.toml already exists in #{testpath}", shell_output("#{bin}/helix init 2>&1", 1)
  end
end
