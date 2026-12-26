class Pnpm < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://github.com/pnpm/pnpm/archive/refs/tags/v12.31.0.tar.gz"
  sha256 "5b0163792888cbbb9540fce420214e2de4c2f0f7d0293718fa3ca2a356dd8de8"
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
    manifest_sha256 "b1d8dc405ac9ffb6f2c9baccff973a6c8d88233eb53c8d30287f769637e1de2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9de24d96ae9808af3411db2981a96e11df3bc8d71208cd8add5d6e248e91f5b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a670f7240f8628170a8c600cfe63b95c0c87a43e40b028948971624aa07d9df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d86fe8d177cd6b13685b7e3aedd8a8bca55b1b29f85e8a95217953de9f4160be"
    sha256 cellar: :any,                 arm64_linux:       "feb20ba122f3dae04c08f5453444e0b88f80c27c9340144408c1ad00a4d04a7a"
    sha256 cellar: :any,                 x86_64_linux:      "c187f8f8bfff4cb615bdcbc8e61693d61dde3a62d96df17470740577fcc2e76b"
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
