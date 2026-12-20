class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxfmt_v0.83.0.tar.gz"
  sha256 "89a91384f165a575cd5c52b95833216062c43f04215cdb1c8a8a7ef7496d6d3e"
  license "MIT"

  livecheck do
    url :stable
    regex(/^oxfmt[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "aee8ae975c1e7caa606d2d85be9073bab872c31a9dc8bd8086fecd33e83e5624"
    sha256 cellar: :any, arm64_golden_gate: "a2c80ab879d51b40347ee9361d1d7875341153f399bac0147c2024212a233a82"
    sha256 cellar: :any, arm64_tahoe:       "479a5f680f45992cbc6c1168900ce6ef9c924e656a96d1c3747ca988362a3de8"
    sha256 cellar: :any, arm64_sequoia:     "758f68c115abfeabadb94007016f2bc03232bf864e6be3dc4e5e2586adefdd42"
    sha256 cellar: :any, arm64_linux:       "867c1b8e9b1ff5d3b2d84361db84b78de4d394f3ec8d11f79bee051eed6d143e"
    sha256 cellar: :any, x86_64_linux:      "550d431479f928ccfd9c0fe9eb2cdbd73e59aa5ad242aed86e8525cc514f268c"
  end

  depends_on "cmake" => :build # for libmimalloc-sys2
  depends_on "pnpm" => :build
  depends_on "rust" => :build
  depends_on "node"

  deny_network_access!

  def fetch
    # napi needs to download all targets
    system "cargo", "fetch", "--locked", "--manifest-path", "apps/oxfmt/Cargo.toml"
    system "pnpm", "with", "current", "install", "--frozen-lockfile", "--ignore-scripts"
    cd "npm/oxfmt" do
      system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
    end
  end

  def install
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["pnpm_config_pm_on_fail"] = "ignore"

    system "pnpm", "--offline", "with", "current", "--dir", "apps/oxfmt", "run", "build"
    mv "apps/oxfmt/dist", "npm/oxfmt/dist"

    # Not using `pnpm deploy` as pnpm-lock.yaml was created with autoInstallPeers
    cd "npm/oxfmt" do
      system "npm", "install", "--offline", *std_npm_args
      buildpath.install_metafiles # replace monorepo metafiles
    end
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"test.js").write("const arr = [1,2];")
    system bin/"oxfmt", "test.js"
    assert_equal "const arr = [1, 2];\n", (testpath/"test.js").read
  end
end
