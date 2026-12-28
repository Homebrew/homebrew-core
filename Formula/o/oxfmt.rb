class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxfmt_v0.85.0.tar.gz"
  sha256 "59afbde450ac45f7472ae7e1113b686b00e1ba022da6fe83e014ac2577e5364d"
  license "MIT"

  livecheck do
    url :stable
    regex(/^oxfmt[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "55b9e0fd4297d72397f8670a959ed6bf6832e9e16f50fb1e39f7e2bfef4aab1c"
    sha256 cellar: :any, arm64_golden_gate: "e5a073911eb6afb2423195d5e07a44bcba4f97ec96f1dfe92576b253d26e66db"
    sha256 cellar: :any, arm64_tahoe:       "35617503c17b90ede8d8a51f90fce9b0ecffdc12fc34864f44f097f167d9c431"
    sha256 cellar: :any, arm64_sequoia:     "6749ce2d5cb4118d07cc85596bdd0b5d65240d2911f367c6ec062f192e6c635a"
    sha256 cellar: :any, arm64_linux:       "6daf321f66050a2cabd4db9a5a39e1dd5a88c703ecb936356df5cba315fc4ea6"
    sha256 cellar: :any, x86_64_linux:      "c1275ffee4c84504935c9749b2e1f40afd7fc1ea7a811f3ae961102bfbe2b201"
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
