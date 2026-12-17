class Aptos < Formula
  desc "Layer 1 blockchain built to support fair access to decentralized assets for all"
  homepage "https://aptosnetwork.com/", browsed: "2026-11-22"
  url "https://github.com/aptos-labs/aptos-core/archive/refs/tags/aptos-cli-v9.7.0.tar.gz"
  sha256 "76b05cafc6985c0a0ce4d993e637aad542380cce8c9164a14dfc4ec7144fb47d"
  license "Apache-2.0"
  head "https://github.com/aptos-labs/aptos-core.git", branch: "main"

  livecheck do
    url :stable
    regex(/^aptos-cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "84abcfe36a004c87a9fda1943d2a5c3b42a3082e26c76226d66a3aceb22df7f4"
    sha256 cellar: :any, arm64_golden_gate: "349d3a216821ff2894d803ccacf5e62ebe485caa22c4c463734c583ec5061404"
    sha256 cellar: :any, arm64_tahoe:       "b78885ba252eb11cb6b63f2e1aee6182f210dfb2e081cfa2df47b1fc9d18ec27"
    sha256 cellar: :any, arm64_sequoia:     "700c2a780c5e9b3639bc8885682655e903023efbecca4e087b0b576d95c20e48"
    sha256 cellar: :any, arm64_linux:       "0a55cbe92fb0471e75e29b801c7cfecebc63aad670606e14d97c17b3654bba0e"
    sha256 cellar: :any, x86_64_linux:      "1d3f461bbd1e4fc802586ccc997cb5f1052004e05abff7a9d9f9ebbf04361a95"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "rocksdb"

  uses_from_macos "llvm" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "elfutils"
    depends_on "openssl@4"
    depends_on "systemd"

    on_intel do
      depends_on "lld" => :build
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Remove optimization to allow bottles to be run on our minimum supported CPUs
    inreplace ".cargo/config.toml", /,\s*"-C",\s*"target-cpu=x86-64-v3"/, ""

    ENV["ROCKSDB_LIB_DIR"] = formula_opt_lib("rocksdb")

    system "cargo", "install", *std_cargo_args(path: "crates/aptos"), "--profile=cli"

    # stdout is not supported, so install manually
    %w[bash zsh fish powershell].each do |shell|
      system bin/"aptos", "config", "generate-shell-completions", "--shell", shell, "--output-file", "aptos.#{shell}"
    end
    bash_completion.install "aptos.bash" => "aptos"
    zsh_completion.install "aptos.zsh" => "_aptos"
    fish_completion.install "aptos.fish"
    pwsh_completion.install "aptos.powershell" => "_aptos.ps1"
  end

  test do
    assert_match(/output.pub/i, shell_output("#{bin}/aptos key generate --output-file output"))
  end
end
