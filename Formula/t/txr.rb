class Txr < Formula
  desc "Lisp-like programming language for convenient data munging"
  homepage "https://www.nongnu.org/txr/"
  url "https://www.kylheku.com/cgit/txr/snapshot/txr-305.tar.bz2"
  sha256 "5b9fe005fd12541b1827de1f8138f9191e0ae2997f6bd26d1257a46969a0f85c"
  license "BSD-2-Clause"

  livecheck do
    url "https://www.kylheku.com/cgit/txr"
    regex(/href=.*?txr[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "48ddf4c2d49ba86a40ecf067dae89375e5e6299f923ba46a0acc53a2b799a78e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "101b1921ee719b33bdc37a6f30cdd231ea263ffa4701a3172bbfe931dc7575db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1bcd6d3fdf6cb1ecb0ae312e5373d55d517d7e84a52e0e51f558767e99698042"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4ecab5bf0e69a57950dce6507d069b926d565b09b106a2b3b1df419bd670cb9"
    sha256 cellar: :any,                 arm64_linux:       "d9c90811171cbb343aae71ee397734a1bb28d4a96f5472b62c2b24530c29299b"
    sha256 cellar: :any,                 x86_64_linux:      "3afc8628904270d0b212b83372a611013927286d198497981a6e6cb39e4fd1ce"
  end

  depends_on "pkgconf" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "cpio" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "libffi"
  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # tests/014/socket-basic.tl needs to bind socket
  allow_network_access! :test

  def install
    # FIXME: 305 `hash_equal_op` pushes `lcell` for the right-hand hash, so `equal` fails on reordered hashes
    inreplace "hash.c", "push(lcell, &pending);\n    }\n  }", "push(rcell, &pending);\n    }\n  }"

    # FIXME: We need to bypass the compiler shim to work around `-mbranch-protection=standard`
    # (specifically pac-ret) causing tests/012/compile.tl to fail with an illegal instruction
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CC"] = DevelopmentTools.locate(ENV.cc)
      ENV.append_to_cflags ENV["HOMEBREW_OPTFLAGS"] if ENV["HOMEBREW_OPTFLAGS"]
      ENV.append "CPPFLAGS", "-mbranch-protection=bti"
    end

    # FIXME: Workaround to avoid the compiler shim suppressing warnings needed during configure.
    # Existing shim logic only works for autotools configure scripts where `as_nl` is used.
    with_env(as_nl: "\n") do
      system "./configure", "--no-debug-flags", "--prefix=#{prefix}"
    end
    system "make", "VERBOSE=1"
    system "make", "install"
    (share/"vim/vimfiles/syntax").install Dir["*.vim"]
    Utils::Gzip.compress(*man1.glob("*.1"))

    # Defer tests to avoid network access. When compressed, adds ~150kB
    system "make", "install-tests"
    system "tar", "-czf", pkgshare/"tests.tar.gz", "-C", pkgshare, "tests"
    rm_r(pkgshare/"tests")
  end

  test do
    assert_equal "3", shell_output("#{bin}/txr -p '(+ 1 2)'").chomp
    # Run tests as upstream has gotten reports of broken TXR in Homebrew.
    system "tar", "-xzf", pkgshare/"tests.tar.gz"
    system "./tests/run.sh"
  end
end
