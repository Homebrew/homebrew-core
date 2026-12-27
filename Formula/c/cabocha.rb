class Cabocha < Formula
  desc "Yet Another Japanese Dependency Structure Analyzer"
  homepage "https://taku910.github.io/cabocha/"
  # Files are listed in https://drive.google.com/drive/folders/0B4y35FiV1wh7cGRCUUJHVTNJRnM
  url "https://distfiles.macports.org/cabocha/cabocha-0.69.tar.bz2"
  mirror "https://www.mirrorservice.org/sites/distfiles.macports.org/cabocha/cabocha-0.69.tar.bz2"
  sha256 "9db896d7f9d83fc3ae34908b788ae514ae19531eb89052e25f061232f6165992"
  license any_of: ["BSD-3-Clause", "LGPL-2.1-or-later"]

  livecheck do
    url :homepage
    regex(%r{>\d{4}/\d{2}/\d{2}\s+(\d+(?:\.\d+)+)<}i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "c4cc4401ff704549f5257fdfa471cfe5566b9e0039fd5b0d882eb56d2ec981a1"
    sha256               arm64_golden_gate: "0dd47ce95870c8be76793f7be4eb49ec59b55ba093a68c73e8c0a1579cfddda7"
    sha256               arm64_tahoe:       "070e36b3670c5d89b8f217c924de3da27b358488b1b39deb2684791b09549f9e"
    sha256               arm64_sequoia:     "6ac90595daae3a6cbe988bfcc2f2ce94f40e3aecd5b5786afd7cabc8ee8c0e89"
    sha256               arm64_linux:       "7251614a0aad00119f55afd61310866213a6d02eb842033818cece25174ca766"
    sha256 cellar: :any, x86_64_linux:      "0de2d74a6fb97b001bcbc4baea5c9432d12e8858705e66b2bbe6468185a10d0c"
  end

  depends_on "crf++"
  depends_on "mecab"
  depends_on "mecab-ipadic"

  deny_network_access!

  def install
    ENV["LIBS"] = "-liconv" if OS.mac?

    args = %w[
      --with-charset=UTF8
      --with-posset=IPA
    ]
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    md5 = OS.mac? ? "md5" : "md5sum"
    result = pipe_output(md5, pipe_output(bin/"cabocha", "CaboCha はフリーソフトウェアです。", 0))
    assert_equal "a5b8293e6ebcb3246c54ecd66d6e18ee", result.chomp.split.first
  end
end
