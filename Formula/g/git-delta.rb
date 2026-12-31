class GitDelta < Formula
  desc "Syntax-highlighting pager for git and diff output"
  homepage "https://dandavison.github.io/delta/"
  url "https://github.com/dandavison/delta/archive/refs/tags/0.26.3.tar.gz"
  sha256 "a0b441d967d0bd1e67bad6ee392ada33d33a9d51ec28fda843e5db83a06e665a"
  license "MIT"
  compatibility_version 1
  head "https://github.com/dandavison/delta.git", branch: "main"

  bottle do
    manifest_sha256 "e56ec3b2174798592dd6320dfb4c095c7556abd988370e83c134e642f2b180eb"
    sha256 cellar: :any, arm64_golden_gate: "9ce2eaaafc08a32e90405b7a652a8622840d33d442605aaed53b3bea759d72c7"
    sha256 cellar: :any, arm64_tahoe:       "256c692d71d329b6fcb66d11636d5d8cd90f42ec1c615668354d7a58f6ede188"
    sha256 cellar: :any, arm64_sequoia:     "c54e65bb8e5e96a1d73d301107d9b7312cc7eb42a78b8a71b77c5d1ca7887293"
    sha256 cellar: :any, arm64_linux:       "16c73e386543430bc3060de181e5c04a65320490e6cc0a04ca6f6f6596de7f90"
    sha256 cellar: :any, x86_64_linux:      "29a7477e5bb76fc1ba2580cdeb1f6c05ad1a7718be5abc4c99cf093b852afd82"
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
