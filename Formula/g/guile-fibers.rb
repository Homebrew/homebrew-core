class GuileFibers < Formula
  desc "Concurrent ML-like concurrency for Guile"
  homepage "https://codeberg.org/guile/fibers"
  url "https://codeberg.org/guile/fibers/archive/v2.0.2.tar.gz"
  sha256 "2c21515efcc64c23e7ea477cc7b727f4cdfd5e5467167c22b4b4cc3f0a88a46d"
  license "LGPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "1487ea380568fd9174e3fda9d7e7fce074e7eac82f32ce9ca02e9c283d7960e8"
    sha256 arm64_golden_gate: "7e7c0fba917cae247f8b273ed598b020dced7ce17e9645c532bc9ab6c64f95ea"
    sha256 arm64_tahoe:       "6e40125fd1411f160649c028692f8e6057e398fd7c966ad70ca36c8c57d3e0d2"
    sha256 arm64_sequoia:     "2933dc24b9ac60bb6f4c3cc36abaf26387b00f789b89449520f677324d5004af"
    sha256 arm64_linux:       "f5da6e8e992b1ae85f1b5bdd89906cf75f5f6a6ac9aa11068147c04cf6404abe"
    sha256 x86_64_linux:      "203c8ee8ec518efdc3aa59d9816b6b352a7cb60ac73b195764f6adcc6df33a51"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "guile"
  depends_on "libevent"

  on_macos do
    depends_on "bdw-gc"
  end

  on_system :linux, macos: :ventura_or_newer do
    depends_on "texinfo" => :build
  end

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    ENV["GUILE_AUTO_COMPILE"] = "0"
    ENV["GUILE_LOAD_PATH"] = share/"guile/site/3.0"
    ENV["GUILE_LOAD_COMPILED_PATH"] = lib/"guile/3.0/site-ccache"

    (testpath/"test-fibers.scm").write <<~SCHEME
      (use-modules (fibers))
      (display "fibers loaded\\n")
    SCHEME

    output = shell_output("guile test-fibers.scm")
    assert_match "fibers loaded", output
  end
end
