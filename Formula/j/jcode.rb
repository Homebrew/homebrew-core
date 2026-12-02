class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.3.2.tar.gz"
  sha256 "e1413181429d2574bb0d12aa79b4cead7719a125fc2b5b327eef4690d4f1209a"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4d3ece35e1e7449672b114280e773400c2efa0b0219f99efea15a34306ab8950"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cad6653cefc6ebf5e343f9317063d148dd74c0fb725a7b111991a544215547aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "197e02ff34138992376e969331f0884e4911b4244037395c161465ede36be405"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f09ac39ee42c65f33de7b23465761db5e016a005eb8b31044a39c0f8949a6970"
    sha256 cellar: :any,                 arm64_linux:       "41c0d3272d9d2e3136dd27c44604c6af7bc8739846ae7c55704b29355040609b"
    sha256 cellar: :any,                 x86_64_linux:      "3e9062e64455d93e2be04394d4fd7f13f33378d4415449c44b4ed9769f6a9427"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access! :build

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Version comes from `Cargo.toml`, which is not bumped for every release tag
    ENV["JCODE_BUILD_SEMVER"] = version.to_s

    # Disable background auto-update by default
    inreplace "src/cli/args.rs",
              '#[arg(long, global = true, default_value = "true")]',
              '#[arg(long, global = true, default_value = "false")]'

    # Redirect `jcode update` to Homebrew
    inreplace "src/cli/dispatch.rs",
              "hot_exec::run_update(resolved_channel, set_channel_only)?;",
              'eprintln!("Please update jcode using: brew upgrade jcode");'

    system "cargo", "install", *std_cargo_args
    rm bin/"test_api"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jcode --version")
    assert_match "Please update jcode using: brew upgrade jcode", shell_output("#{bin}/jcode update 2>&1")

    system bin/"jcode-harness", "--cwd", testpath
    assert_match "alpha2", (testpath/"sample.txt").read
  end
end
