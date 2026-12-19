class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.714.tar.gz"
  sha256 "971e222f4130b1b6a016ad405e4dbc9c10b864b5b45ac1631471b451996b59c0"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4fa21c2eb1306ab1487ec59dd9fd3e434e299e8ccaeb4a0c32902eed2444d638"
    sha256                               arm64_golden_gate: "22f4598093c00dcd103c4d0c26e71b78163cf1a76912ac63f6d0f721aece1708"
    sha256                               arm64_tahoe:       "0bd158cb4de920d71b933117d32e4a020c149b30258e30558b939b70fd80e4f0"
    sha256                               arm64_sequoia:     "675c7908a3f96cd47ea73115dabd017bd61c7e4fa1c5f63fa25852c93b65dfb8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0724024ecbb4ad15c883c50df169e5385473c66fa0ff5e11b63f610d4849762d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b1cb9efd970e3217d5d5f01551a02177a50c9096135c094678c547d9a8c6aee1"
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
