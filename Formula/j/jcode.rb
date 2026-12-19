class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "ac718e8a619c3ca2c7ec6a063f9b2f3f3ccf1f9de1dfb070be335c51f556ccbe"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b7a2511bbc3928ee22c0d336ffe0a9ab1964a0ecb091cdbd48d38d17dc72089c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e09d9c093b585149148bfd28e69d700171d89f448b1edc37e83ef756a29f20c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e05e82eb69573d6008908780a2a6d25e0448fde009ab747a091937439932920f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c2fe8f231df0c5c1710deadfe79a343bb8e1b5aa442dbe9f5b28fa13e5e2e0b"
    sha256 cellar: :any,                 arm64_linux:       "58b047d4044bb3439b1523911ac236a25a37d6aa48fc7add5dbcbfa3d9a5391d"
    sha256 cellar: :any,                 x86_64_linux:      "fa84aeb071acb606309acef6572a0f6529c0f6bade503164d217d2b596053482"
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
