class GitDelta < Formula
  desc "Syntax-highlighting pager for git and diff output"
  homepage "https://dandavison.github.io/delta/"
  url "https://github.com/dandavison/delta/archive/refs/tags/0.24.0.tar.gz"
  sha256 "52b415a1a25a65d571ac1e40c1b104a03e2fc7c3e017da5947cda426367505e5"
  license "MIT"
  compatibility_version 1
  head "https://github.com/dandavison/delta.git", branch: "main"

  bottle do
    manifest_sha256 "1b04d0c8ba1721a52e860846d2f84a12c79ff46fc77c02094f4a10b9c49c4daf"
    sha256 cellar: :any, arm64_golden_gate: "b9b4cc87e183cf79c37bac3fb37a564837ecc9e0f5ce5ea02d03e381bb2db09c"
    sha256 cellar: :any, arm64_tahoe:       "7d4dd60883969ac6c3c9c01619cc6c2c97abbcdb891e67781167691f54920d81"
    sha256 cellar: :any, arm64_sequoia:     "85aa87c42245832f37355d1f9479d0694ea2ccce4571a0be63fcbc09c8f92f44"
    sha256 cellar: :any, arm64_linux:       "d51e2896d5e5973483a95926b635e1c29b6325f42ee26222470918508803877f"
    sha256 cellar: :any, x86_64_linux:      "b2c3f4bca332f4c951c6234cdc058979731025bf26fe28eae6ed800c4e209b08"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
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
