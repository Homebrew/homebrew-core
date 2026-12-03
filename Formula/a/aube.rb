class Aube < Formula
  desc "Fast Node.js package manager"
  homepage "https://aube.en.dev"
  url "https://github.com/jdx/aube/archive/refs/tags/v2.11.2.tar.gz"
  sha256 "0b4678a40fb346d347b8dc651c67f6c625b6d54adade1e38559fcf055ba8e6c3"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f1f1a781a15eaa8247ba41bd7d14a74aa28d1f663828d11f34305aec05360dc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "987cffd494c0730283a25b56f3fbfbec141b00edd2876e354a8c1d3e19c2b8ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "659c1c0be4659034cb82f4940925157a903cab3a8cd313a2e3fcac3b59e85a39"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5336747dcd341d8cc9739df5f0f5c6383fb10aedff9fc624675283ac961ffb46"
    sha256 cellar: :any,                 arm64_linux:       "5ae530a42160cf1275984a437fa81bdee354c2d1b0293d2ae40d24572909dee0"
    sha256 cellar: :any,                 x86_64_linux:      "f641b3408e2c06d80b51b705d1b3e61f3c049bb14c35eec640b9d00c6087acd3"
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
