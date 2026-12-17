class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.12.1.tar.gz"
  sha256 "21bb3c68b0ed370b76adf224f88f850d99d6c4832076958d7507657ffa73da1a"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a8fd3df207e20a7376a86614223206c01861446c697befb1cb3a443706959d71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48ec3304f5557f47261a26a6ec7731c08c294e48158ceff548443bacd46d4a40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d6a54f74c783aeb2ed67f504eec29998be558db694ac2740cc7a042346f7c193"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0039452ea8630be6cdad5fc1e4b344534bd3577a48d6d76af53db3785659f558"
    sha256 cellar: :any,                 arm64_linux:       "fa16c1a1a0b473f6ef3f29964b917383186de46267a7bc05b636c21e445d5bd8"
    sha256 cellar: :any,                 x86_64_linux:      "d2ee303a2b87b029701a85e1032aa5128950b45809f9570602d296018d81d5a8"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "usage" => :build
  depends_on "node" => :test

  # Test installs a package from the npm registry
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/aube")
    generate_completions_from_executable(bin/"aube", "completion")
  end

  test do
    system bin/"aube", "init", "--bare"
    system bin/"aube", "add", "cowsay"
    assert_path_exists testpath/"node_modules/cowsay"
    assert_match "< moo >", shell_output("#{bin}/aubx cowsay moo")
  end
end
