class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.712.tar.gz"
  sha256 "8984490ed9bc16fc3bf2d82044f296b312d4da1097f0400330e1989a0ae61914"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e9dd9efc6a97b39771521394c3b3fb22757391a85632ead22becdf59900003a8"
    sha256                               arm64_golden_gate: "7da90104020208ff1bb5b7ee256c4cfbf6d9cc0a8e14418bfe0f1a02f71a14b3"
    sha256                               arm64_tahoe:       "1504ad92d17723920555743d5e6741530083d1ceddbb2cf960ab8a658b40e8a8"
    sha256                               arm64_sequoia:     "d180594fcf60db0b643ff85e54c6c2b5809f0103a6857adec92210d6893fc918"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b1d1e5d9473ddfa7a798cc4cb1e39e36c7e8eb0be3bd24ad32861164ffbd8bb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dca83401af8324b9a50f67536e3d0513f03717859d96bfec5766b76fb50cf3b6"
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
