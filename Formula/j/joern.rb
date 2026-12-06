class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.701.tar.gz"
  sha256 "c60be6392f5727cf42bd1ab2e6b1408ad1c21a4576735939a9b729b18d7ab1c8"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "3d4a24375fbe3343ad611d898234395824f2b38eedb4665da94b8e9f64039747"
    sha256                               arm64_golden_gate: "cc7b7af2d57bc02b0a3db01d587ef12163e9f05174233d5162f70ec49b34cc52"
    sha256                               arm64_tahoe:       "2569c618ff4b417048c27ca6a2406283b82f4875bf20fdbb513b707d80f403b9"
    sha256                               arm64_sequoia:     "25ed0118bebc513647aa5d7bcdfe60d8be2f1f4e897fb0751fc2adb69680025e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cb89318bc5db9c762d8456090fd5f5dd1ee15dd9fe9a0ab856dffd8bcbebb046"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "83be9f77bff699d4ed46f68a6088a559581c1fe0141065a55e3662f396ced49c"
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
