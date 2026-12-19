class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.11.7.tar.gz"
  sha256 "9b9ed963c8b0a6158f25701be211c2530338ae9df38766212a61b492c844e776"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "477e255bf765536e7c235b8f7f7135451ae47266fd5b15db5a6281e8ed735c92"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c5f1b063695ea61e93c93aa3a25fbb8e47f1d0bc18b38c180b9753b3c29e5b0d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53b9ecbc248ae99dd3d51788b45b277874e1439b07a83ad4414678ffe6966163"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "687aff082fc186c2b2a8940d3302f45606b9ae4d713659d2e206bb5868d3ad59"
    sha256 cellar: :any,                 arm64_linux:       "2072a789a4fbf9aabff3eafe6e1ffaa701d57a593b8f8ed64daa3baa37d41543"
    sha256 cellar: :any,                 x86_64_linux:      "da212147959cdb34a1255bc9bb547468ad233affd88af7998c7e2a29046b99c0"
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
