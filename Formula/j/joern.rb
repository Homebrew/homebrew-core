class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.699.tar.gz"
  sha256 "ba857156aeea3bbd17e6dbe3010ba6efad8d540e613430ca8b38c91423a4ed01"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "6833952d5a1096f95f4fa525dbbfdf83b9213105bac35cd9fefe783ec1c38fff"
    sha256                               arm64_golden_gate: "6ff20d8169874610e121b17f33af4096a34c31aaf3f54546977a7ccc4676ad2b"
    sha256                               arm64_tahoe:       "335c8173ca9861ae4f40d90c39aec86c542e659606847a51b3854e1d8a6cba90"
    sha256                               arm64_sequoia:     "e9b239a73e7f6a7a80f495e76537d4ff46f3ebc81c51a81fe74a02a97b204a01"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "352d29d3d951225ba025f5080d75c03b86d887050088ab628da74c6332a49f96"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "329238d0c08939f8152dec84c6053cfccd4d27aab83f8a3e90b60ddb1ed933e9"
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
