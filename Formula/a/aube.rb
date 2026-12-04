class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.11.3.tar.gz"
  sha256 "b67877f478221b8dcb253f80d88d0cf6d58032a4db8dea4fc76faa05606a396b"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1abe12fac562b97217234f51f0c5b52e48c8716fbb0498c97c8f3143423bacd6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ecd146143a480c042adfd4fa999ca18d5ad9b76b1bb656d06318957a69dd1754"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3bbad5e39702ca8d922855093d281e3a1b3edb3c67955c06798a72a367b55842"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cce51475a92f52e84dcba620bd92c37523f0b882c7a25d440afd2d90007f8fc8"
    sha256 cellar: :any,                 arm64_linux:       "06ed93dae6bf8593b3bb318d01aa5cf9633d6e2d50564d22d48e2b06d3512060"
    sha256 cellar: :any,                 x86_64_linux:      "a3b933dc37fa92396b479326dffc583c2b60828ce896ddd263af40a5b0f12d42"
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
