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
    manifest_sha256 "a5bef2430f60441af38fdc0ced01e372ddafd61a7445981afe38296767b9b720"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8fa8287bbdfa2702c02f2d5c01a0d48d480a59d326049c2891f522b8159406f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "616694a5a0bb393283cd2ecde44ac12e0a2fc42321f46a3b6bf33a59cfbfb88f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d18565136ccc7503aa07bf53d6699335afb1014061daba9441f25ecde03adee0"
    sha256 cellar: :any,                 arm64_linux:       "a1e6323e35a968b9b51799ec48893609f7d40416541338264a85830d3dca0b34"
    sha256 cellar: :any,                 x86_64_linux:      "39b146fc97caf37e1c8506f158e4940a2ef996ab339169a237fe5051d82c8be9"
  end

  depends_on "pkgconf" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "libffi"
  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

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
    system "make", "tests" # run tests as upstream has gotten reports of broken TXR in Homebrew
    system "make", "install"
    (share/"vim/vimfiles/syntax").install Dir["*.vim"]
    Utils::Gzip.compress(*man1.glob("*.1"))
  end

  test do
    assert_equal "3", shell_output("#{bin}/txr -p '(+ 1 2)'").chomp
  end
end
