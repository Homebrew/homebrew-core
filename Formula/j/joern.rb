class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.702.tar.gz"
  sha256 "4eaeb47cee9d32854dafdbfa77690b8acc2973082ab0bb4922eb5ad3f81a8710"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "003937c5cf1721f8b078b818704308d22fd474a65f815f7037bd0347a7abdc57"
    sha256                               arm64_golden_gate: "f017af0b84a6e4c0dadfc1106cf6234e1eb5c8f3a644f41bd45992fa8884cf60"
    sha256                               arm64_tahoe:       "0a88d76c5546f1037d1158374be2c765ef38c9e9474a09a8ac6e77a8e53d14bc"
    sha256                               arm64_sequoia:     "03f73aedfa04a937b50e555ab3d2f3f9e9ed2897864ee84c4e023a86bfcc7f03"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d7197add03a6b346c1b4885a2f0277577565b837ca5faf8747205eac2143a55f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8127d6306fb7491a4b5b548b76094721f5a3d0387920d90af1db3be6f7542551"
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
