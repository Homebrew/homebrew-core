class Io < Formula
  desc "Small prototype-based programming language"
  homepage "http://iolanguage.com/"
  url "https://github.com/IoLanguage/io/archive/refs/tags/2026.12.07.tar.gz"
  sha256 "b3c5cd35d03e8e8f571a421491055bcddce11ef055cf92cd836451b906934ffd"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "9645721ceed4aa7202030436c59790bda39e6931e4d238c7dd70fd5a3c174e85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "397bba6f0fd648106b41320a0da234579b02bf910966c811f8329391a9a137f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "397bba6f0fd648106b41320a0da234579b02bf910966c811f8329391a9a137f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "397bba6f0fd648106b41320a0da234579b02bf910966c811f8329391a9a137f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3aad723007048dbeed8180b4a15dae3bde3e13a6268c26aec25b318c1dbb93ee"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3aad723007048dbeed8180b4a15dae3bde3e13a6268c26aec25b318c1dbb93ee"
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
