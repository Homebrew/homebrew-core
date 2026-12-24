class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.718.tar.gz"
  sha256 "8f17511c0925d29a37226cac7313838d9f68e0d65c0eb04bc4bee81f7c2432c1"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1fd21c3cfb5a23c1fe4e26d9b3b18a1da50f4037db476d31b089a0c9c11a1639"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29dda6c5716fc44f26c80032f3ea55d1e8ee40049243326bbc590dac79e4c947"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fad3f63c6fd28948c4c7e755a72dbfa949d1d0212626c13383b1b100c21b1d6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "132cd79f60d390b92ab4f5e69b95797ff0664ec8240db6f3ad4b3be5d6f2953c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6ec248764002d286d41dac30fde1c082eea6e5d7bde90352854a202ae44f9703"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e0f27d495e4e29f85026fc3430a26982fa3033148b4e32e596aaf9bf2adeb8be"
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
