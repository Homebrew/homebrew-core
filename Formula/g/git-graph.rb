class GitGraph < Formula
  desc "Command-line tool to show clear git graphs arranged for your branching model"
  homepage "https://github.com/git-bahn/git-graph"
  url "https://github.com/git-bahn/git-graph/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "852f255d7ff45bc29b552ac206c95660a406a510d7be51df1f5558b8f8743093"
  license "MIT"
  head "https://github.com/git-bahn/git-graph.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0a966e72426fe3fac3c900a21890d07a4730181ec00308403aa52b187b8087b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7310340300988ea1e941426ab9e71d8d5748e6c927df7cbb0dd6f95d91196bf7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8bb33755d58ff0e138198e5309ebfc20bd23a535b26e59973043fe0c7a01733"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "416c84dc0e8f0cf20c6eb242c885099db0d3fc8e469f58166899244a3d421f47"
    sha256 cellar: :any,                 arm64_linux:       "ce0b850b7e0ed2d84bafd39396dba5235a2d6689a9b093e2d1288a435834d217"
    sha256 cellar: :any,                 x86_64_linux:      "2931a698ff71b437f818bdd4ddfd7d00ef6756d16afc65d0598bbf54b4fa4566"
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
