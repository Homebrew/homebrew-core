class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxfmt_v0.83.0.tar.gz"
  sha256 "89a91384f165a575cd5c52b95833216062c43f04215cdb1c8a8a7ef7496d6d3e"
  license "MIT"

  bottle do
    manifest_sha256 "92b0af075d52caba76325cedd47f0813192f6c0cd45c8d59b9c9d495ccd9992b"
    sha256 cellar: :any,                 arm64_golden_gate: "a55ccde549de787919bfc193c1e106c62a8611d6620751d7ff6fda150171f9af"
    sha256 cellar: :any,                 arm64_tahoe:       "a55ccde549de787919bfc193c1e106c62a8611d6620751d7ff6fda150171f9af"
    sha256 cellar: :any,                 arm64_sequoia:     "a55ccde549de787919bfc193c1e106c62a8611d6620751d7ff6fda150171f9af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eef0340ffe10a58906d86dcf89bcf36f6fb702b71e6326d965b620994bc4b35a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "10d8cd4c933fb6210420b87a66646e43561ad5ee6bf1f1b7f960470204925653"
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
