class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "a85b272ee80f9e6141b20f1b24ac84c50b260cc7aa8619ba58002d4593a5b4d5"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a49fceade3197310f27ae8c67b71ce89f75ee2b0bf3e53794a3048212e942705"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4fee6ebf0ceb81496728d4966a2e23a433b92650d760497fa228991ccbbe959e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "20794512d4a73666bb01ee076906ec1d7137ce642a24e53dd3a3f4f2058499eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14b2e5afd9b97455372225be26f91430fbd53c431a6b3a3f3a02f0dc183480d7"
    sha256 cellar: :any,                 arm64_linux:       "4aab393a87268e86dd00da9adddfd3940321765127f159ddbd6899f4fcd02c65"
    sha256 cellar: :any,                 x86_64_linux:      "7c04ebcad76e72a8123a9f19635fb426df946057f2efe7307a93bb7211520da5"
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
