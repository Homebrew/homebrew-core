# No head build supported; if you need head builds of Mercurial, do so outside
# of Homebrew.
class Mercurial < Formula
  desc "Scalable distributed version control system"
  homepage "https://mercurial-scm.org/"
  url "https://www.mercurial-scm.org/release/mercurial-7.2.6.tar.gz"
  sha256 "925cae0dda1a97406ef999e53c92a1d18ef375add42e2d35415bf48115a31799"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.mercurial-scm.org/release/"
    regex(/href=.*?mercurial[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a21fd68e3bf3718359c367c78ddec8b6f6256975b6b9a84503eecfb1fcd7f7bd"
    sha256 arm64_golden_gate: "340a403c6f3565f55e4aa66bc3ffa2168e3eebdb302658d824931b3dff148deb"
    sha256 arm64_tahoe:       "a0be301fbd844b7b21bf2708a26df58ddd4b71e60577fb6cc2c6d7be71e1dc92"
    sha256 arm64_sequoia:     "d785fc477be2744916fa144b7062160cb432b0a5b098a0cc30e0900abd9b4ba5"
    sha256 arm64_linux:       "d120e887b7e2de18324c4211624c7a2477f757977b26a10b3d1ce3de1791faaf"
    sha256 x86_64_linux:      "d6eb02d35bb8261964b836009bc49cee83a722e776455f6d39dcf6283e57093f"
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
