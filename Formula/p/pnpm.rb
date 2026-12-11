class Pnpm < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://github.com/pnpm/pnpm/archive/refs/tags/v12.29.0.tar.gz"
  sha256 "b625af82df0424c4e5ce68de25417c2b35de4fba5980d70112e00bac04a2f946"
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
    manifest_sha256 "24c97bfb837a3240619349a53b3758e5e991f35ede0419c8e9d9a2ecb57b0b77"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59901ee546c9747a37141c8309d364b904d5437e7918662f17afb06bb49d2e6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "282b6976a60b3cc7486f417abf262899435a7a95f9c4a2ec87e8bfd830b1ecdd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f85569282985d239ba16ff83b497beff74fba7e48abbc4811ff236b0a0a7723"
    sha256 cellar: :any,                 arm64_linux:       "919d9f482048c3b351db3cfb26fa134d70190468be2d375864c45d68128c04e1"
    sha256 cellar: :any,                 x86_64_linux:      "27d5f767f3e26e796b6e504ded1fa9141846b5247fe4cb9438be15cee2742c67"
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
