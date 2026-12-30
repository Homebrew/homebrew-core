class GitDelta < Formula
  desc "Syntax-highlighting pager for git and diff output"
  homepage "https://dandavison.github.io/delta/"
  url "https://github.com/dandavison/delta/archive/refs/tags/0.25.0.tar.gz"
  sha256 "01039e7f14e2a42c79498b188291f8a739153848fd2b8a0e1613102cb4a940fe"
  license "MIT"
  revision 1
  compatibility_version 1
  head "https://github.com/dandavison/delta.git", branch: "main"

  bottle do
    manifest_sha256 "78723da9f16d7c2a8769a4357fcc68f7bda96267778aafd2a76c30667147e5e7"
    sha256 cellar: :any, arm64_golden_gate: "e12b87266fa99ae6f266519401fb1bf41324b9d4c20ac8bc2b1b93478767bd22"
    sha256 cellar: :any, arm64_tahoe:       "14b36a4ca4684ad2e4b22cbe8b6a7eeb9afee870759500f6ebeb12129e27ed71"
    sha256 cellar: :any, arm64_sequoia:     "5673fb59d763492e8c646278d643c6a32adf51a5c7f2ded5a0e6ef794e018ee9"
    sha256 cellar: :any, arm64_linux:       "37a2b7b449141471e8862535d0fdb8953632bb621c7bc00f30d294267a6662de"
    sha256 cellar: :any, x86_64_linux:      "06f80fc08c7e966b938d494f92907479539e0f1dc2c860feaf4db0089748ddd9"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/dandavison/delta/issues/2498
  depends_on "oniguruma"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"

    system "cargo", "install", *std_cargo_args

    pkgshare.install "themes.gitconfig"

    generate_completions_from_executable(bin/"delta", "--generate-completion")
  end

  test do
    assert_match "delta #{version}", shell_output("#{bin}/delta --version")

    # Create a test repo
    system "git", "init"
    (testpath/"test.txt").write("Hello, Homebrew!")
    system "git", "add", "test.txt"
    system "git", "commit", "-m", "Initial commit"
    (testpath/"test.txt").append_lines("Hello, Delta!")
    system "git", "add", "test.txt"
    system "git", "commit", "-m", "Update test.txt"

    # Test delta with git log using pipe_output
    git_log_output = shell_output("git log -p --color=always")
    output = pipe_output(bin/"delta", git_log_output)
    assert_match "Hello, Delta!", output
  end
end
