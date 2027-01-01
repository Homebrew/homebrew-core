class Znc < Formula
  desc "Advanced IRC bouncer"
  homepage "https://wiki.znc.in/ZNC"
  url "https://znc.in/releases/znc-1.10.3.tar.gz"
  mirror "https://deb.debian.org/debian/pool/main/z/znc/znc_1.10.3.orig.tar.gz"
  sha256 "68f3f6641b480c041010c5596e1234043e05c9137eda06233845017603095f5b"
  license "Apache-2.0"
  revision 3

  livecheck do
    url "https://znc.in/releases/"
    regex(/href=.*?znc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6373d24c455dbe51ed9beec95d8e84a60e55a8fa41895d2ede3e28772af12af2"
    sha256 arm64_golden_gate: "cb54d81b080778d1c969447a23df4c5e351f28cad36f4b8c540fffeffa02afbd"
    sha256 arm64_tahoe:       "b9c7b43fe8b8fd203dcaaa76754ef2d682fc33fe226964055febf10b90a10b69"
    sha256 arm64_sequoia:     "90a889fdb39e66ee6f60805936addb3a906f99ef612658431c341bd935991529"
    sha256 arm64_linux:       "34563117bdf5f3abb50d1fe93b41203948ecb749d41e4f45c82e3c3859f99c58"
    sha256 x86_64_linux:      "5c28a2d5782c01f7228f1a097ab8814f936f8c11cc1156981e480d70928b9852"
  end

  depends_on "cmake" => :build
  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "cctz"
  depends_on "icu4c@79"
  depends_on "openssl@4"
  depends_on "python@3.15"

  on_linux do
    depends_on "cyrus-sasl"
    depends_on "zlib-ng-compat"
  end

  # Backport support for OpenSSL 4
  patch do
    url "https://github.com/znc/znc/commit/94bcf919e1163564e637df8d437585bc7b55e7aa.patch?full_index=1"
    sha256 "973548dd60d3cec8f079f4b62dc341e8965c3da08735dc20b6c73d77bedef98b"
    type :backport
    resolves "https://github.com/znc/znc/pull/2024"
  end

  deny_network_access!

  def install
    rm_r(["third_party/cctz", "third_party/googletest"])

    xy = Language::Python.major_minor_version python3

    # Fixes: CMake Error: Problem with archive_write_header(): Can't create 'swigpyrun.h'
    ENV.deparallelize

    args = %W[
      -DWANT_PYTHON=ON
      -DWANT_PYTHON_VERSION=python-#{xy}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Avoid references to Homebrew shims directory
    inreplace lib/"pkgconfig/znc.pc", Superenv.shims_path/ENV.cxx, ENV.cxx
  end

  service do
    run [opt_bin/"znc", "--foreground"]
    run_type :interval
    interval 300
    log_path var/"log/znc.log"
    error_log_path var/"log/znc.log"
  end

  test do
    mkdir ".znc"
    system bin/"znc", "--makepem"
    assert_path_exists testpath/".znc/znc.pem"
  end
end
