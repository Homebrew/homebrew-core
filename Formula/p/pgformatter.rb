class Pgformatter < Formula
  desc "PostgreSQL syntax beautifier"
  homepage "https://sqlformat.darold.net/"
  url "https://github.com/darold/pgFormatter/archive/refs/tags/v6.0.tar.gz"
  sha256 "9f826f8226629eddb4f66841a9a48d6c2ee651408597eeb1cd04032e9282cea4"
  license "PostgreSQL"

  bottle do
    manifest_sha256 "b670f2bab416a68445c24df37535ea8c47627bdc5365b3801003ed3e1f61b132"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e327d4c7781ca81bd3aef38c245e00d4b306e69678b881a3a7cf7debd7926bda"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e327d4c7781ca81bd3aef38c245e00d4b306e69678b881a3a7cf7debd7926bda"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e327d4c7781ca81bd3aef38c245e00d4b306e69678b881a3a7cf7debd7926bda"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "31384f7dceb2308d2bf563196b3dea10d9767bc30173d03b512f37f373082329"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "31384f7dceb2308d2bf563196b3dea10d9767bc30173d03b512f37f373082329"
  end

  deny_network_access!

  def install
    system "perl", "Makefile.PL", "DESTDIR=.", "MAN1EXT=1"
    system "make", "install"

    if OS.linux?
      # Move man pages to share directory so they will be linked correctly on Linux
      mkdir "usr/local/share"
      mv "usr/local/man", "usr/local/share"
    end

    prefix.install (buildpath/"usr/local").children
    (libexec/"lib").install "blib/lib/pgFormatter"
    libexec.install bin/"pg_format"
    bin.install_symlink libexec/"pg_format"

    # Build an `:all` bottle
    rm_r share/"perl" if OS.linux?
    chmod 0755, [bin, share, share/"man", man1, man3] # permissions match
  end

  test do
    test_file = (testpath/"test.sql")
    test_file.write("SELECT * FROM foo")
    system bin/"pg_format", test_file
  end
end
