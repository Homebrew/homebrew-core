class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxfmt_v0.84.0.tar.gz"
  sha256 "5a02d07cdfaeda515d440002748c130b0803707a65d3f84cc9302893290eca53"
  license "MIT"

  livecheck do
    url :stable
    regex(/^oxfmt[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e85ae1a0e1782bbc5eb3428219cf598a802c357c06212bd4e5e46919e5503d95"
    sha256 cellar: :any, arm64_golden_gate: "601e2ba996c4c67c3227284f46dfeb7040105c2231ea69bb9253fedabfbb5c03"
    sha256 cellar: :any, arm64_tahoe:       "8cadd0daf2e67cff5f6732beef1db0e38df29214af2b3dbf9e7feb67549f8edb"
    sha256 cellar: :any, arm64_sequoia:     "ede53a79b0e4b80e8a28f9c45374b66f09de606cc56056ca403049fbcf798243"
    sha256 cellar: :any, arm64_linux:       "0cfa4ef40cef46dc8970e54cdc862cf133dada0019ba01a50defd2d479e5f20b"
    sha256 cellar: :any, x86_64_linux:      "ee232a158a350643ee5b83f80887705015d33d925dc4f3f8488d645be901f2fe"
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
