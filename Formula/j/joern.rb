class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.697.tar.gz"
  sha256 "5d44fba50da452971d614e5f94018cc996230aa1252970966170b32bfa021620"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2b0b3b4abf887f55ca92d85ca7001f60be591791f8f6e37a152dc47c44c3ab79"
    sha256                               arm64_golden_gate: "17be61a2cb18fe27399c9c519f43493aeddb4b1a02567c44ff3f4071f6480aea"
    sha256                               arm64_tahoe:       "1dc7d0c0e3b2149cc13d2b2b964ed59c5f4f0ef1b021ea859b3985ebc0b9c426"
    sha256                               arm64_sequoia:     "8be4fad443a5288be9953b3bca30f9cce495f54d6bc5c54c7a9f979b3274c0e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d308cfe4b209a6daa8d2147a8680a94649b4a0b6174af2ecac6128e1fb6cb9be"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b87028d1890b59a7cb6c29dc84db588233f3fda9ba0eb3cd2ad4db7815a1a8aa"
  end

  depends_on "sbt" => :build
  depends_on "astgen"
  depends_on "coreutils"
  depends_on "openjdk@25"
  depends_on "php"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    system "sbt", "--server", "stage"

    cd "joern-cli/target/universal/stage" do
      rm(Dir["**/*.bat"])
      libexec.install Pathname.pwd.children
    end

    # Remove incompatible pre-built binaries
    os = OS.mac? ? "macos" : OS.kernel_name.downcase
    astgen_suffix = Hardware::CPU.intel? ? [os] : ["#{os}-#{Hardware::CPU.arch}", "#{os}-arm"]
    astgen_suffix << "-mac" if OS.mac?
    libexec.glob("frontends/*/bin/astgen/*").each do |f|
      f.unlink unless f.basename.to_s.end_with?(*astgen_suffix)
    end

    # Special case for `SwiftAstGen`
    deuniversalize_machos libexec/"frontends/swiftsrc2cpg/bin/astgen/SwiftAstGen-mac" if OS.mac?

    libexec.children.select { |f| f.file? && f.executable? }.each do |f|
      (bin/f.basename).write_env_script f, Language::Java.overridable_java_home_env("25")
    end
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      void print_number(int x) {
        std::cout << x << std::endl;
      }

      int main(void) {
        print_number(42);
        return 0;
      }
    CPP

    assert_match "Parsing code", shell_output("#{bin}/joern-parse test.cpp")
    assert_path_exists testpath/"cpg.bin"
  end
end
