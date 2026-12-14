class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.709.tar.gz"
  sha256 "f1984cb9375b720a8987b7b9b7bf10487a771e8190106b1550cfd02598779739"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ffc982e3276e5063b48e691636a0771c98549172a2548655d5db587c2f4b11b1"
    sha256                               arm64_golden_gate: "3955981aab01aeb00534be5fd0114cfb63033f364ff130326acb0277aaed1558"
    sha256                               arm64_tahoe:       "f94d40b3f52febaf1e284169bb1c1a6a21837c42f86cf213825efcee9db4dfa5"
    sha256                               arm64_sequoia:     "a4293aed4898a511b0c66b15627b7501e815dc932640c21b44c4c5460cd25fbd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a0b5aa70215e48767b5ebf5928da1660ac73deb380ed44345de0c28f18a30d68"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ed9fc99b9b54a6a853169e7c539dad3ec769eab5668a90a5d22f178ac5186f35"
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
