class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.14.0.tar.gz"
  sha256 "f85515a81d5ce32ed46d934ad9fed0b51357fa6f82b19113577cbf68e0049c7b"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1031ff963b5b1bf8b8437d1693aff63307c4a3f779d4696d69a46a381d41f3f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "636be05242a188a7f91a916f49a60864df0ca0bc77e7c11c31b2af016604ba5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "849c6746c732e835c5fa52a1707edbb74dba979259b477411f3d0cb4ff179b45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e99775759a2a065b690b064a44d5e05161709cba7a7c8c3efba12e5765277505"
    sha256 cellar: :any,                 arm64_linux:       "c906476df393d0e1a83fb5d150e1f0fc0640c07353e75d12fcdc6783b5d10009"
    sha256 cellar: :any,                 x86_64_linux:      "1938baf95692f1df076734306461fcff5128a2d7521971af54bd566b658269fd"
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
