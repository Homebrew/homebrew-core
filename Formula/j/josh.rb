class Josh < Formula
  desc "Just One Single History: Git projections and sync tooling for monorepos"
  homepage "https://josh-project.dev/"
  url "https://github.com/josh-project/josh/archive/refs/tags/r26.12.04.tar.gz"
  sha256 "a4bf5c7c06f86ae3a1655592d8cd57239de2c27f3e4dfed6ab4eed086ce7381b"
  license "MIT"
  head "https://github.com/josh-project/josh.git", branch: "master"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Used as the version string when building outside of a git checkout
    ENV["JOSH_VERSION"] = "r#{version}"
    system "cargo", "install", *std_cargo_args(path: "josh-cli")
    generate_completions_from_executable(bin/"josh", shell_parameter_format: :clap)
    # The zsh script is written to be sourced: drop its `compinit` preamble and
    # unquote the command name so `compinit` can autoload it from `fpath`
    inreplace zsh_completion/"_josh", /\A.*?^#compdef 'josh'$/m, "#compdef josh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/josh --version") if build.stable?

    system "git", "init", "--initial-branch=main"
    (testpath/"sub/hello.txt").write "Hello, Homebrew!"
    (testpath/"other/ignored.txt").write "ignored"
    system "git", "add", "."
    system "git", "commit", "-m", "Initial commit"

    system bin/"josh-filter", ":/sub"
    assert_equal "hello.txt", shell_output("git ls-tree -r --name-only FILTERED_HEAD").strip
    assert_equal "Hello, Homebrew!", shell_output("git show FILTERED_HEAD:hello.txt")
  end
end
