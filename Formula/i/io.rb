class Io < Formula
  desc "Small prototype-based programming language"
  homepage "https://iolanguage.org/"
  url "https://github.com/IoLanguage/io/archive/refs/tags/2026.12.24.tar.gz"
  sha256 "9e589682d3817249ee75540efb4abf95b7d9dbf37109122bfea4ff3027c75c22"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "3a5eaced87ac818eec1c08a678f937722e83b2be658b2619545ac3d9deec2d4e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fc44038567f2d3e43fba1b9946b34c09de277bf7c9aa48fded0d8e5ac8d2b11c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc44038567f2d3e43fba1b9946b34c09de277bf7c9aa48fded0d8e5ac8d2b11c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc44038567f2d3e43fba1b9946b34c09de277bf7c9aa48fded0d8e5ac8d2b11c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "26666efdb3bfed7ac04c59cca01a9693d7a815dac48c399563aa3c9278b4bf69"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "26666efdb3bfed7ac04c59cca01a9693d7a815dac48c399563aa3c9278b4bf69"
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
