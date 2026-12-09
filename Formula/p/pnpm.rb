class Pnpm < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://github.com/pnpm/pnpm/archive/refs/tags/v12.28.0.tar.gz"
  sha256 "d04599788b7534572b5554d383fa2b3940e1ef2e2d2f65c59dfe2245166ba99b"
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
    manifest_sha256 "fbb22b5c99d94d0ba5d48b28f5c128478ace719ff824058236335945bf5cff84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "532e199667884cfd6a6f955a4682ede2c6acf5e7d53507a391be6ca023121bc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a16a01ebcc96905733216e08ebc90538cea3e6b718bfb6f35fbe85975da3e5e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2640c645922db56fc6ee6560b6d98083389e7ed3a4e9e178f4de819364e8689a"
    sha256 cellar: :any,                 arm64_linux:       "d7344830f32fa475fcbf45e14dfd6b384fc682099c233d54fee2f75eeb8ad7c1"
    sha256 cellar: :any,                 x86_64_linux:      "3c0fe66a7b5aa6fb75855162a7a26aefaaef53b812e5fc88e6e397eee1df7533"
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
