class GitBranchless < Formula
  desc "High-velocity, monorepo-scale workflow for Git"
  homepage "https://github.com/arxanas/git-branchless"
  url "https://github.com/arxanas/git-branchless/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "e71f3e0b6cdbe9948dcabd6e70a18a29285d8a6af3e54bf91192f1aea7099c7c"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/arxanas/git-branchless.git", branch: "master"

  # Upstream appears to use GitHub releases to indicate that a version is
  # released (and some tagged versions don't end up as a release), so it's
  # necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "60c89f2ea6a79142e88880e9315f1ab92c62e4df15012308c404fca37c3fe804"
    sha256 cellar: :any, arm64_golden_gate: "c5b9133a7be6d1964f33deeb432eed40673cc95e18ccd1e97671ccb30e1ae6c1"
    sha256 cellar: :any, arm64_tahoe:       "2c69506384997b67d054bd451250cec683a70e80da0792c950d657e7beafb206"
    sha256 cellar: :any, arm64_sequoia:     "518b0dedd8a74cf52f5dc6e995b4cc11d3229be07eca1a33afccfaaef14b2597"
    sha256 cellar: :any, arm64_linux:       "074c73c6d2dfc5af69f9d46dc5013eb90c94e68bcca296dee4c2c814a998f848"
    sha256 cellar: :any, x86_64_linux:      "c09584ddc611117cdd6ce59b759ba37585ed0152a2786ad62f664ba1d6c60933"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/arxanas/git-branchless/pull/1722

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    # make sure git can find git-branchless
    ENV.prepend_path "PATH", bin

    system "cargo", "install", *std_cargo_args(path: "git-branchless")

    system "git", "branchless", "install-man-pages", man
  end

  test do
    system "git", "init"
    %w[haunted house].each { |f| touch testpath/f }
    system "git", "add", "haunted", "house"
    system "git", "commit", "-a", "-m", "Initial Commit"

    system "git", "branchless", "init"
    assert_match "Initial Commit", shell_output("git sl").strip

    require "utils/linkage"
    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"git-branchless", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
