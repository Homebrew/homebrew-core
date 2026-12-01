class Pnpm < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://github.com/pnpm/pnpm/archive/refs/tags/v12.25.1.tar.gz"
  sha256 "6aa1c85248952b6823306b43c69c3c6ced4a9d51e302b677ffaaf317c6d7bda2"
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
    manifest_sha256 "9ba2fb6ee5932babdcd9faac7950b50a137332c341efa618d23121b983c0b11c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "def4631f024555151fc9ff1cbe7f7862e555cec0face10ecd2a1be19e138e914"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2c03d2ef67f70da1b132aeb6f2f98b9a9d943a9de0992d5ea3d2192659f2eb5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "558e289e512f25120a1d8e38f01e995c19b2cfcbce4da224d108fcf24fa3fed1"
    sha256 cellar: :any,                 arm64_linux:       "0d0573e58767a238a4d66640a1968ce58ea5e9c814ed37da87cd9385d31d79dc"
    sha256 cellar: :any,                 x86_64_linux:      "890b2fdc4e7c7e02c886b697cf57c010feefcd2d9f15db3e0eb7a3afc84aa05b"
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
