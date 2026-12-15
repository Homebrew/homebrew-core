class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.12.0.tar.gz"
  sha256 "222f987765da1e82a31feee39aac93deda8f32f9c906077fa3b9550ce313409d"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "69b14b0e90298feb6956f3e3d10cb0744a520962e4de4cc97744213cf7fd33bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aac4ff474fb3899fa1fc331a742d58b295c9c5e073449379653fb0c1764d1b12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29004b874871b4015213322179bc1e1a7a8ce0d86120fe0dbc31a30b02a17d7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c60449b1a4cf6166efd254d4c19a8ddde262d5ca934a409ce5132ce3f6b88255"
    sha256 cellar: :any,                 arm64_linux:       "5be3d51a384b0347ed20586f360710ae0e147a7e925cc9ff72a8d4bec92ef2ca"
    sha256 cellar: :any,                 x86_64_linux:      "27c48691a258b86e3f40823520d6f454677c21a2f6cab55523225950685e2ff6"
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
