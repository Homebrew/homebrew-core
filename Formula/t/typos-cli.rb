class TyposCli < Formula
  desc "Source code spell checker"
  homepage "https://github.com/crate-ci/typos"
  url "https://github.com/crate-ci/typos/archive/refs/tags/v1.54.1.tar.gz"
  sha256 "ed17d016ae6876954df126ce72005d6c248f9467360856c542fe2eeef5b2f5dd"
  license any_of: ["Apache-2.0", "MIT"]

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "48b48dc565870b6908e1f643aafa02c3ee534a6d345253fbf106508c0e170fa6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95c0b03f8447db7a205fdae0312827db3a3c70d83072d1b7d176794c7c8b7cc8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad5475718aa8097c729819bde9ed903fc46792163158041abe6769f54ca26e48"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8f4f407660bcb0ac4eb883ccbbb65b1a59148154178ee6cb9f545dc15352d72"
    sha256 cellar: :any,                 arm64_linux:       "d45e82b49ab02c40049f158d2442b69eab90cc49db0b5b009dacf81ded5abd1c"
    sha256 cellar: :any,                 x86_64_linux:      "d42b733ce20b99866d5722cf8d96b3b52d0f6d3b031327221d4d61b3a202c442"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/typos-cli")
  end

  test do
    assert_match "error: `teh` should be `the`", pipe_output("#{bin}/typos -", "teh", 2)
    assert_empty pipe_output("#{bin}/typos -", "the")
  end
end
