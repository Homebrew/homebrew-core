class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "b04e9b7542d5b8cc2218b5e5094bc23cca306c9f7fcd2fd6a6d2ebecd921286e"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dba65febbec65942c3a77befad3713de73ee584eed94b1f34e5b42f549dd3fd6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "473861cc770ccf828c9a68789ac2df1af2894cc943aac6fd85f04e0391eb43f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56083b751bc9821786345aafadb68bb4b438838a75c80ad8330d0b29547e1a61"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "073278e087a2c90d7964ee07355d636a82cbd53c8e9e32cbe36e178c46a5a23b"
    sha256 cellar: :any,                 arm64_linux:       "b9c26638f0dd900867326ca189e0794426920a1b30b93c850cd33f583ac1f8cd"
    sha256 cellar: :any,                 x86_64_linux:      "f1d1ae988e39fbf03692a212f678c0bd53a7798c4c422ba59dc847cc169c3bea"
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
