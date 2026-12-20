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
    manifest_sha256 "94d8a171fb5114a8ef6571f21ee3a0f54702e3a0d888e57984a2da1f460ad0b0"
    sha256 cellar: :any, arm64_golden_gate: "7aaa032a604821f09b845887d25869cb165fdc0868cb814d9ac66fc1e3a00b30"
    sha256 cellar: :any, arm64_tahoe:       "11922582a4380916165e6fa484ecddbdbb3b2b68b7b19ec71134f9e6c13fe404"
    sha256 cellar: :any, arm64_sequoia:     "343170ca116020cca70e8472f8330c0bd0ffe274ae928f3a78839e84d5d3d852"
    sha256 cellar: :any, arm64_linux:       "a478f6aeb3b968098f0fa6ea313a45e6ae48f858d4b0606c2b88ecc112395424"
    sha256 cellar: :any, x86_64_linux:      "81c67d1cffb5d893312b6874be338e064ed2edc0d8385b1f185a1a704076be43"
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
