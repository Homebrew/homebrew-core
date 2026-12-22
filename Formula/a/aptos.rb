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
    manifest_sha256 "ed45e161733d792a2acb6985eaff81855742fa1c52479daafd69630fd2b2578d"
    sha256 cellar: :any, arm64_golden_gate: "1aa785e8b7bdaa782ccf5d65ef7c558d1be7549e58cb3aec6e8b9f8d5e80d0bf"
    sha256 cellar: :any, arm64_tahoe:       "34f7b1569e2da0813675e51ca7274aa3a23b8cf0928b238b7118415c57eb7b05"
    sha256 cellar: :any, arm64_sequoia:     "d30a1b0712fa6ff67696fbed2b8d540e36d3cdcda6999257c4f4aa1b337ac75b"
    sha256 cellar: :any, arm64_linux:       "deb86d85eaa0153731c935cbe23a657152be846758e60ea5b70df10ad2cb4877"
    sha256 cellar: :any, x86_64_linux:      "ed95c17c995897cd438a9c9713cbca1752c6fefba2a915bb8f3b6977b3660f2f"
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
