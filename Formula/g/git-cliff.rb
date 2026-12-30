class GitCliff < Formula
  desc "Highly customizable changelog generator"
  homepage "https://git-cliff.org/"
  url "https://github.com/orhun/git-cliff/archive/refs/tags/v2.14.2.tar.gz"
  sha256 "fbbb1f8ade8e9affeaacd632bedc94ac898fb726516f2f5a86d1bfba947635f4"
  license all_of: ["Apache-2.0", "MIT"]
  revision 1

  bottle do
    manifest_sha256 "47dfcc777e3503c883639b02dea8cc44a0fb2b273f95f245800a64e1d5ac930b"
    sha256 cellar: :any, arm64_golden_gate: "4cbed832930a83f0029445abcd96e2f348395088c266b75dfea06b59c90a9bc4"
    sha256 cellar: :any, arm64_tahoe:       "980625d28940bc24a5104a527dc6bcf8f94e9425c8c7e8e847cdd2ea7f088297"
    sha256 cellar: :any, arm64_sequoia:     "11eacba72541b28e4b85d4f9dfd5d13ac9d2f93485aa8e2df1f8592b56c6ee4a"
    sha256 cellar: :any, arm64_linux:       "c22d0c852de6bbc41e30b97e2c65a2c3e87b1da6c13b36e89e51b5dd00f2c271"
    sha256 cellar: :any, x86_64_linux:      "9a5787a18e6bf0cdcd81001fe6e73f81ca8b768bce639e820733cab2860d0389"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/orhun/git-cliff/pull/1718

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args(path: "git-cliff")

    # Setup buildpath for completions and manpage generation
    ENV["OUT_DIR"] = buildpath

    # Generate completions
    system bin/"git-cliff-completions"
    bash_completion.install "git-cliff.bash" => "git-cliff"
    fish_completion.install "git-cliff.fish"
    zsh_completion.install "_git-cliff"

    # generate manpage
    system bin/"git-cliff-mangen"
    man1.install "git-cliff.1"

    # no need to ship `git-cliff-completions` and `git-cliff-mangen` binaries
    rm [bin/"git-cliff-completions", bin/"git-cliff-mangen"]
  end

  test do
    system "git", "cliff", "--init"
    assert_path_exists testpath/"cliff.toml"

    system "git", "init"
    system "git", "add", "cliff.toml"
    system "git", "commit", "-m", "chore: initial commit"

    assert_equal <<~MARKDOWN, shell_output("git cliff")
      ## [unreleased]

      ### ⚙️ Miscellaneous Tasks

      - Initial commit
    MARKDOWN

    require "utils/linkage"
    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"git-cliff", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
