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
    manifest_sha256 "9d2a0520eceebb86550970f2235563a3c5812985bec596d8fe37cc00bb52fd1a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "209172450caca79e09352968fc48da86e39c28726a2268647884c327f8ff06b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be2f603051e8078a1ae29c747af171811846236e6ef5c6ef1eefd2a93aeef715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3470905361fe5dde069248b59d78d3581255efeaf68b5fd6800bad3c0aa6f6f7"
    sha256 cellar: :any,                 arm64_linux:       "e1c3961cc9b187003248b16f73c71e852989e9c2a15ae8133f9a95bec1888a59"
    sha256 cellar: :any,                 x86_64_linux:      "728c63fb3bc4fac6428011d596d614192f2008dd88cd58a970b3bf8b6bead4e0"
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
