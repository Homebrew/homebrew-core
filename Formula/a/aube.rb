class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.11.1.tar.gz"
  sha256 "c537f4919fb6f11bfc591fa73c85c0666d377bfeb179ecc958232d347cc2a1e8"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "31063f7206f262ee0db3209fe07373c33708bb9f1f1d60fdffe5bc2da0fcccfb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79faddb3262b40fc1aa27a7988cf00af5c2ae58670856be450324e0ec3163504"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c48c85876021a9fe2705a9619d6f96cc53dc514d685e0d165e857833250cb7ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a904dd441a7680238fdafb92f48534c366afffa3c0e8ee7f2c51fa2bdc3e5737"
    sha256 cellar: :any,                 arm64_linux:       "d065eee60cf17816abb54b8e581c110e83356b658e6b57962213760a46d4c8c2"
    sha256 cellar: :any,                 x86_64_linux:      "a01db8aafc5dded9b66f16379815fe6ebe1a9b3b3e78abecf62dfeda579a04a8"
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
