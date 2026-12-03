class Pnpm < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://github.com/pnpm/pnpm/archive/refs/tags/v12.26.0.tar.gz"
  sha256 "cfab0ce87ffd3678de43dbd3c183314b46902b7ca6c73fd67eba6dd987eb1fef"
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
    manifest_sha256 "0caafe013261005165bb07132fb8a122607362b243c4de06e0fb995d4449e60a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "52015b5c111354865394a61b0d5e6c5a8032ee11e1fa8ce829492defe19bb7a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "47669dbb23519a1c813291e617af3607c45c3a57a1c88b8f79abe67700e13f20"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2e155fe553fa24f711495959fedd93cbc7fac0c9341bb883c61c3249eb2847f3"
    sha256 cellar: :any,                 arm64_linux:       "991bd80cb228241118461089ff8032b3125ae0b1748e8c0bb92164f40a8e6a11"
    sha256 cellar: :any,                 x86_64_linux:      "5bbb973c1b8af8c6ffa65a4cbabacaad82a9ce53f4dd7a8f6374b783a17d2ebf"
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
