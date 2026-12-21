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
    rebuild 1
    manifest_sha256 "a73c3c4aed3c79d81913ba11c13d599392feb7ef4c79b61d2deee8eb0981571a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9cfcad0a05584fc0257bf01ce79f0d6be19f105f466aaf15f312909b6680581c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eaf3154a67ef817506718b32f82c794e10c2bb0039c46b18ee4d35f30d5a874b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6cf20774f68e8823571f96c5a802c038fd2a1369875482a2e63cbcec95d3ff35"
    sha256 cellar: :any,                 arm64_linux:       "5771842c96568935b4d6e7a4c817bf873b643da4012b57ac9f4c5cfc14e5e527"
    sha256 cellar: :any,                 x86_64_linux:      "d5cb2a65796325f8e5d3e8bdc64de26b4c96507361d40615b6f3a591e507cd0a"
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
