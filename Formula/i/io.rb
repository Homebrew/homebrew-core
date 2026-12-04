class Io < Formula
  desc "Small prototype-based programming language"
  homepage "http://iolanguage.com/"
  url "https://github.com/IoLanguage/io/archive/refs/tags/2026.12.04.tar.gz"
  sha256 "2a9b2c077b7c4caf475f16e6b392cc3a54d766aedbdd222bde4ded7fc005d1a9"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "bf1a7d7d0f6c9e3d6f1a56f19f1ae052a7495261c75f87c52a30203fd9a1d157"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "24af80b99e91b9a441ec2a801c8e2469eb5e61e46d539d9ac8568b16b034407e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24af80b99e91b9a441ec2a801c8e2469eb5e61e46d539d9ac8568b16b034407e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "24af80b99e91b9a441ec2a801c8e2469eb5e61e46d539d9ac8568b16b034407e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b3c88ba9f52a7ff15d5198034526009fbd09e073ea572df819cfcabb00ffa1cb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b3c88ba9f52a7ff15d5198034526009fbd09e073ea572df819cfcabb00ffa1cb"
  end

  depends_on "lld" => :build
  depends_on "llvm" => :build
  depends_on "wasi-libc" => :build
  depends_on "wasi-runtimes" => :build
  depends_on "wasmtime"

  resource "parson" do
    url "https://github.com/kgabis/parson/archive/ba29f4eda9ea7703a9f6a9cf2b0532a2605723c3.tar.gz"
    version "ba29f4eda9ea7703a9f6a9cf2b0532a2605723c3"
    sha256 "d311cd3d051965485bff1c89a3980df7ad0ee3f9c0f33c18964d8c1cc32ef2cf"

    livecheck do
      url "https://api.github.com/repos/IoLanguage/io/contents/deps/parson?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  deny_network_access!

  def install
    resource("parson").stage buildpath/"deps/parson"

    # IOASSERT returns an IoObject, not the UArray these two functions return.
    inreplace "libs/iovm/source/IoObject.c", "IOASSERT(ISSEQ(seq), CSTRING(slotName));", <<~C.chomp
      if (!ISSEQ(seq)) {
          IoState_error_(IOSTATE, m, "Io Assertion '%s'", CSTRING(slotName));
          return NULL;
      }
    C

    cc = %W[
      #{formula_opt_bin("llvm")}/clang
      --target=wasm32-wasip1
      -resource-dir=#{Formula["wasi-runtimes"].opt_pkgshare}
      -B#{formula_opt_bin("lld")}
    ].join(" ")
    system "make", "WASI_SDK=#{formula_opt_prefix("wasi-libc")}", "CC=#{cc}", "HOST_CC=#{ENV.cc}"

    libexec.install "build/bin/io_static" => "io.wasm"
    (bin/"io").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("wasmtime")}/wasmtime" run --dir=. "#{libexec}/io.wasm" "$@"
    SH
  end

  def caveats
    <<~EOS
      Io now runs under WASI, with filesystem access limited to the current
      directory. Native dynamic addons and Eerie are not supported.
    EOS
  end

  test do
    (testpath/"test.io").write <<~IO
      "it works!" println
    IO

    assert_equal "it works!\n", shell_output("#{bin}/io test.io")
  end
end
