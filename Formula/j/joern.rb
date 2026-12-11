class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.706.tar.gz"
  sha256 "ced7cdfc0e35d64cff544ba34ebcc70fc2200364a81af293e82bd6174fb60557"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "016d9ae5dea5a0969f5dc48b7eb8e4d089774ef26dea6dcfa15ef2327650d8fe"
    sha256                               arm64_golden_gate: "5fc5491f7a1fa47d0ca2ef05f9c291a16bae7f099217d4be2195aec8d7246f79"
    sha256                               arm64_tahoe:       "2b371724e78748b170a079a4839edf38d863fdcd64173d1ca021e213282f4720"
    sha256                               arm64_sequoia:     "f5d59ff346eaf0c06d6e4f56314892d7de2e1ff1829e47f2f508f6629a708361"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e67a5c572ccf1f384c7499a7faa1672aa7f2c85e8ece24940f6d411c79f912b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b1ae0a3fe8b5d406bce2995f2a420346ab49652a797d66ae6f2e45a3e338a6a2"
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
