class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.717.tar.gz"
  sha256 "1de5933bdb4c10000b012e18b7660320c50184cd4c3a3a6122eec7afacf9d3f7"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f86ca03eb6352ff2241076280c813cbf63023179c925545bdd5d6b362189d8f6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4a7bf6ee70243cc4a1aaf3db4231bd071413981e133a9685d75e07c3ecadf7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4a7bf6ee70243cc4a1aaf3db4231bd071413981e133a9685d75e07c3ecadf7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4a7bf6ee70243cc4a1aaf3db4231bd071413981e133a9685d75e07c3ecadf7e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fde8435843f406655b9d4a9cbb6f97618b4cd7342e3841e1b66a6a62b0c9cd3e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "995d83bfdfcc9432e05c37f5a898df1b5bda19747143b8ddec4692ee6fce05f2"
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
