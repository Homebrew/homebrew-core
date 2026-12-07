class GuileFibers < Formula
  desc "Concurrent ML-like concurrency for Guile"
  homepage "https://codeberg.org/guile/fibers"
  url "https://codeberg.org/guile/fibers/archive/v2.0.1.tar.gz"
  sha256 "abc742b2df3feca5cf2c36b72a4a19149f2b635afc50f676549a76e866906869"
  license "LGPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "56343df4a8bac404fb99dc29525590237c41fb74c57d949d1ebc9d401961933b"
    sha256 arm64_golden_gate: "9de61639b0a7a05cbadabf6442296e4b2b4c11a1804d9d4463876f1c64cc90d7"
    sha256 arm64_tahoe:       "320a6fa34368f67040976069e3a06334163d4afa480969caacc4aa38b24d1666"
    sha256 arm64_sequoia:     "ae9dea8024143c946f1f835e7b69b5c1286719e491301ec0877359238556133e"
    sha256 arm64_linux:       "da24bdccee59612d557cbc00172c8a78bc9d8c028b3a9009746ce12037a5937d"
    sha256 x86_64_linux:      "98248fc9b04548812aad38b761f876a50bd60d3530f4efc357aaeb2b30bb01a6"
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
