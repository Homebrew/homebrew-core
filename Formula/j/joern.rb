class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.715.tar.gz"
  sha256 "eeda22a71c4fdd3e07db2f1af76377e9fb8761908eb0a2b003f695073817adcf"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e3ed2620d5a8e18134b939e7ddeee1f148982fd0d47770e0190e308656e4f60c"
    sha256                               arm64_golden_gate: "a0f7a65c04a79132b483ad0d30dd468a291f619e307e9e6a76a27e4d21f19542"
    sha256                               arm64_tahoe:       "0e4fe8093d31553a534fbab35b073f823e7311506fd1dea2d431fbfdcb2b5d67"
    sha256                               arm64_sequoia:     "617c02f497a0f98e87c217dd144cdcdc856b091ddc9429a88f42a604906a455b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2f5afcdf6ed309c6903a10edb11a3755f839333fb80701c23d58e7ef7afcdd34"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f73cf6b6c77ba9978b6915b79b4918fec1c59fd4f01a2c046fff859a8adbe9c7"
  end

  depends_on "sbt" => :build
  depends_on "astgen"
  depends_on "coreutils"
  depends_on "openjdk@25"
  depends_on "php"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "sbt", "--server", "stage"
  end

  def install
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
