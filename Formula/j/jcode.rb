class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "466c50431717862ef11051e9c32ad74df9a59067d3ea45aba530a98607e8027f"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3ee5bab0bd06507685098f0d01b9dff6310e1892b338b6b914bb16eb1f7b5b48"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f2cd0b77cedcb2bea4776f915103ead9c5123131a1395aa4865e16ac1ca9c29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a461756d7410fcf0e22596d3cf2f139451106b530784f4d8a9587f0a0d9499c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f41bb55b846c430fd874dfd14630e8d3674d7a695b6c443c4716f9e549de52b"
    sha256 cellar: :any,                 arm64_linux:       "2983e9aecf294242900f29c9b9a031b8d54ceba823e2abce0c0a3afa9c78b377"
    sha256 cellar: :any,                 x86_64_linux:      "0d8f69b5b47354169d7ac6b436f9f72f36a9f66071f6051b0ce18dbc8fe03133"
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
