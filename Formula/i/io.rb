class Io < Formula
  desc "Small prototype-based programming language"
  homepage "http://iolanguage.com/"
  url "https://github.com/IoLanguage/io/archive/refs/tags/2026.11.30.tar.gz"
  sha256 "1e436c1d5fdc409ba5d2591ef70fd4cb3d4ca53103e1ab14d2e3095e438dcf64"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "5ff0ac925afc91bcda624a1a4c20184a49e39b8374abbe681a89f01c36cf2874"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ea86a1d9b50e23698b1a1d185ffe18f01ce3b3f86725caaa32990a6c0ce8998"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ea86a1d9b50e23698b1a1d185ffe18f01ce3b3f86725caaa32990a6c0ce8998"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ea86a1d9b50e23698b1a1d185ffe18f01ce3b3f86725caaa32990a6c0ce8998"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2f13db39fd5638a45ea5c8033386fb15e7c43d4cc2f5f4ba738e87a0f9aa437f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2f13db39fd5638a45ea5c8033386fb15e7c43d4cc2f5f4ba738e87a0f9aa437f"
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
