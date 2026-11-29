class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.695.tar.gz"
  sha256 "bca3d88b6d389fe00c2f697224bbc54220f07bbee441b65f3e95c9588235b892"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "08017cde73ef40e19e1fc95ebe5e8de22d0ea70de242a0170376be28f8018e77"
    sha256                               arm64_golden_gate: "93864560d1d340c5a280dc788934127e8d3fed8c9955209313ae266eb1560f63"
    sha256                               arm64_tahoe:       "93864560d1d340c5a280dc788934127e8d3fed8c9955209313ae266eb1560f63"
    sha256                               arm64_sequoia:     "b285ad299d7175420ca9aa3f996b0b65c898bae2e4b5d9bb341fc77e18c17adb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0cb9c4fadc4265a37f169640c23d2b19ad305aa223e82e07828f3650978f7ff9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "153b50fe0d05f18703877072f0e8442d54375fd64555f97f6e2c4717fca5404d"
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
