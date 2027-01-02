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
    manifest_sha256 "8f7518cc4d931e8e06ad812fb90de89eae77d5c708a64931dd1b2f6e85460f89"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5388cd2100f1197714a71616f0c973b6a373f1de8210cae1b5b7698afde40eef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ffe8256c0b7ff8439c98fcb854ef0bff22f46f01437b0ba1246ece1ef5c0f85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77fd8e6f31e9f61b04197179a65a86d888650bd41fa6a6bde8c51a91cbe88a2e"
    sha256 cellar: :any,                 arm64_linux:       "66f6a1f55fa8e60ece29f0a63598b09368f5bbb72725cdc75f9b9444e1932f26"
    sha256 cellar: :any,                 x86_64_linux:      "582fdd862e8b2d63d72158fbdbc04c8b57d97becab7ac7c190fde41db61b9976"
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
