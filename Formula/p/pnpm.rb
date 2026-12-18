class Pnpm < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://github.com/pnpm/pnpm/archive/refs/tags/v12.30.1.tar.gz"
  sha256 "fab45374787cee4a7e26c7e2ec4d4a8ea00d6256e671e5250b2cbb038da50e07"
  license "MIT"
  compatibility_version 1
  head "https://github.com/pnpm/pnpm.git", branch: "main"

  livecheck do
    url "https://registry.npmjs.org/pnpm/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "3beccc1c43e35beac5c3c01bdb8a2fc015d2de01476a3eda3efe7f2d94694953"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8ed6103853f22f16f192e0ede8f347ef8d14c203b2dd3fd558a35c34417baab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b56894c4b6d40f871185f48f4b313629bab82034599821b1bae06ef8b21b7dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d6edcf37816a0c9db348e9a9b2ad1175abce9d3d8ca2a397e675dd9131f38f84"
    sha256 cellar: :any,                 arm64_linux:       "82a738725f4be474486cf0d5e83aa6815ab343459b0ee07233561a286b61bd44"
    sha256 cellar: :any,                 x86_64_linux:      "5f3c4052b67a0d8a6ec41e9df06fdfb88fc653b196b6931a97b3955e0c2eaf3b"
  end

  depends_on "esbuild" => :build
  depends_on "node" => :build
  depends_on "rust" => :build

  conflicts_with "corepack", because: "both install `pnpm` and `pnpx` binaries"

  deny_network_access!

  def fetch
    rm ".cargo/config.toml"
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "pnpm/esm-loader" do
      inreplace "package.json" do |s|
        s.gsub! '"enhanced-resolve": "catalog:"', '"enhanced-resolve": "5.26.0"'
        s.gsub! '"esbuild": "catalog:"', "\"esbuild\": \"#{Formula["esbuild"].version}\""
      end
      system "npm", "install", "--workspaces=false", "--omit=optional",
                    *std_npm_args(prefix: false)
    end
  end

  def install
    ENV["ESBUILD_BINARY_PATH"] = formula_opt_bin("esbuild")/"esbuild"
    system "node", "pnpm/esm-loader/scripts/bundle-runtime.mjs"

    system "cargo", "install", *std_cargo_args(path: "pnpm/crates/cli")

    # Upstream ships these beside the binary as shell scripts rather than
    # symlinks: the `dlx` injection for `pnpx`/`pnx` matches on the name of
    # the resolved `current_exe`, which a symlink would report as `pnpm`.
    { "pn" => [], "pnpx" => ["dlx"], "pnx" => ["dlx"] }.each do |name, args|
      (bin/name).write_env_script opt_bin/"pnpm", *args, {}
    end

    generate_completions_from_executable(bin/"pnpm", "completion")
  end

  test do
    # `pnpm init` writes a `packageManager` pin naming this exact pnpm, and
    # every later invocation resolves that pin against the registry, so
    # anything that must run without network has to come first.
    assert_match version.to_s, shell_output("#{bin}/pn --version")

    system bin/"pnpm", "init"
    assert_path_exists testpath/"package.json", "package.json must exist"
  end
end
