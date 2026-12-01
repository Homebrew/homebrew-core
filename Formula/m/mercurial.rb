# No head build supported; if you need head builds of Mercurial, do so outside
# of Homebrew.
class Mercurial < Formula
  desc "Scalable distributed version control system"
  homepage "https://mercurial-scm.org/"
  url "https://www.mercurial-scm.org/release/mercurial-7.2.5.tar.gz"
  sha256 "717da551ddd9feb301454cd9a24623122c15d5d1929a55b71afd8ae0c0b9e239"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.mercurial-scm.org/release/"
    regex(/href=.*?mercurial[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6a527b181d580a00ee323b34e3f28286a0a23e432604b00422381a8fa429b5f1"
    sha256 arm64_golden_gate: "0a16e4d17c829246362757b18f80b3e4c178cf5a42a745243f62c439d555a2c6"
    sha256 arm64_tahoe:       "3acc890bafa02661d8549813d228b595f63c2850bcea3af841ac0a7020520785"
    sha256 arm64_sequoia:     "68fc8f6497c5aabeae5c228b57f9c90abf0a0017515894228dd1bd2eadac708f"
    sha256 arm64_linux:       "3f10b403daf84bd6367b6214e02bb412e075de649ab72b21e022a4f4ed23eddb"
    sha256 x86_64_linux:      "e5d1eba1cc03d82642e64c294975654363d9ed23ec268509f477b2d8399da358"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    system python3, "-m", "pip", "install", *std_pip_args(build_isolation: true), "."

    # Install chg (see https://www.mercurial-scm.org/wiki/CHg)
    system "make", "-C", "contrib/chg", "install", "PREFIX=#{prefix}", "HGPATH=#{bin}/hg", "HG=#{bin}/hg"

    # Configure a nicer default pager
    (buildpath/"hgrc").write <<~INI
      [pager]
      pager = less -FRX
    INI

    (etc/"mercurial").install "hgrc"

    # Install man pages, which come pre-built in source releases
    man1.install "doc/hg.1"
    man5.install "doc/hgignore.5", "doc/hgrc.5"

    # Move the bash completion script
    bash_completion.install share/"bash-completion/completions/hg"
  end

  test do
    touch "foobar"
    system bin/"hg", "init"
    system bin/"hg", "add", "foobar"
    system bin/"hg", "--config", "ui.username=brew", "commit", "-m", "initial commit"
    assert_equal "foobar\n", shell_output("#{bin}/hg locate")
    # Check for chg
    assert_match "initial commit", shell_output("#{bin}/chg log")
  end
end
