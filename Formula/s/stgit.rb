class Stgit < Formula
  desc "Manage Git commits as a stack of patches"
  homepage "https://stacked-git.github.io"
  url "https://github.com/stacked-git/stgit/releases/download/v2.7.1/stgit-2.7.1.tar.gz"
  sha256 "f793d1bb09f2c4183bcf0380bb2ef8fc4d62fe5a10bf29e440ce4993336a75ef"
  license "GPL-2.0-only"
  head "https://github.com/stacked-git/stgit.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9aa6971d03d7bd81a1c36796e8ceac37514dc8bd4b514a4ac12dc2f614617486"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29dacd1bc8468a757bda8265fc34ce621f5bfcdc2582b71afc01f8fd0805d761"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a65778721bf458f96004b3e67cad3d7f07ddb3695be680db7a98e7308093161"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bdb96bc9dacbc852c6053fbbb661e24836b47ffe161fe9046e86a2ae959b26c6"
    sha256 cellar: :any,                 arm64_linux:       "362b1d1c853af09a106a441b67a722daf07ad61ae65746576c608d94d2633cc8"
    sha256 cellar: :any,                 x86_64_linux:      "506228becbfb10250fbf4fe211a6ed7bdf233bbf65161209a84fc7ecc9e82c40"
  end

  depends_on "asciidoc" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "xmlto" => :build

  uses_from_macos "curl"
  uses_from_macos "git" # needs git >= 2.2.0. Consider using system git on Linux once RHEL 7 ELS ends

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["XML_CATALOG_FILES"] = etc/"xml/catalog"
    system "cargo", "install", *std_cargo_args
    system "make", "prefix=#{prefix}", "install-man"
    system "make", "prefix=#{prefix}", "-C", "contrib/vim", "install"
    generate_completions_from_executable(bin/"stg", "completion")
  end

  test do
    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "brew@test.bot"
    (testpath/"test").write "test"
    system "git", "add", "test"
    system "git", "commit", "--message", "Initial commit", "test"
    system bin/"stg", "--version"
    system bin/"stg", "init"
    system bin/"stg", "new", "-m", "patch0"
    (testpath/"test").append_lines "a change"
    system bin/"stg", "refresh"
    system bin/"stg", "log"
    system "man", man/"man1/stg.1"
  end
end
