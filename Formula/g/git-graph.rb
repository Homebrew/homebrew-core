class GitGraph < Formula
  desc "Command-line tool to show clear git graphs arranged for your branching model"
  homepage "https://github.com/git-bahn/git-graph"
  url "https://github.com/git-bahn/git-graph/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "8882680569e7a77d11a790fab934804a5c4762eb6513988638cee3f2de0d0c1b"
  license "MIT"
  head "https://github.com/git-bahn/git-graph.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b296222b48d495333accf208279f73f98554ebbcc434b6707d853e78a1a8a320"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4db6bb1ba51ef9ccd5c431da4cc316b1f081dd48baec687e52f012fa24b7eef7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe27c30deca413158c48f5cd2f90d6b81b7b25042dcd4571706ad8ee039dc41b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1268376d3ae88204df9026dafd38f6d36e35c86de5e33704359bfd0d023338ac"
    sha256 cellar: :any,                 arm64_linux:       "519edd5a0f007f0254d12dfb49cf6faf6682ef357567eacfe68765069f75621d"
    sha256 cellar: :any,                 x86_64_linux:      "f7e2362fc513c5072236b65dd106e2e6bb3ac7a06932eee32dbe45a9af70b6ef"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Refresh the release's lockfile while retaining existing dependency versions.
    system "cargo", "update", "--workspace"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/git-graph --version")

    system "git", "init"
    system "git", "commit", "--allow-empty", "-m", "Initial commit"

    output_log = testpath/"output.log"
    with_test_process(bin/"git-graph", [:out, :err] => output_log.to_s) do
      sleep 1
      assert_match "Initial commit", output_log.read
    end
  end
end
