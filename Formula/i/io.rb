class Io < Formula
  desc "Small prototype-based programming language"
  homepage "http://iolanguage.com/"
  url "https://github.com/IoLanguage/io/archive/refs/tags/2026.12.03.tar.gz"
  sha256 "63d326ca8ecc6e5858a332acfeab6ae50881153ea06e6dcffdd7ac24383e3890"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "9dad453e00ced8138b7e5e44f9ccbfb7bd111d6ab67d99666b313a0c6c3ebd73"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "853c48dae5dab380409a716e51f2d2ab7c2dccdd540a09d743d68bbedf538b9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "853c48dae5dab380409a716e51f2d2ab7c2dccdd540a09d743d68bbedf538b9d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "853c48dae5dab380409a716e51f2d2ab7c2dccdd540a09d743d68bbedf538b9d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5cc987c89210022c7327a8783a6e65fe968aeeeca863c99c3ee0473dbc8dd8f9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5cc987c89210022c7327a8783a6e65fe968aeeeca863c99c3ee0473dbc8dd8f9"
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
