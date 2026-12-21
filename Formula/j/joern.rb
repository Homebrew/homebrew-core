class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.716.tar.gz"
  sha256 "c6892871f129b0801cbe0b0010ce21b2e0b13cd514983be3f240f2ea647b46f4"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c0c279bfddb5bc3edce5bd405a8e5d3fb125541b6133fbef7c98b0de79fafe4d"
    sha256                               arm64_golden_gate: "405c9018ff94cd51f91ffcb8af78b532e64bef987e3be2a392e27f9e4e4e475d"
    sha256                               arm64_tahoe:       "9e2cbb9ce92f01914ec1278842a164724bfe8fbf5370762de3453ec7e7e5b34f"
    sha256                               arm64_sequoia:     "5bd8ce3a3e60329ad082d094bdf68a2b877ab8a7c2158bfc0837953a691ea2e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "40466eb01c4a9ede14bb780c6958af5531908fee5f6a438f27fbb67d1f4f5067"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fe5e6a617feb05a64e1e4eec19599cb5f569e258bfd402ea5fe4e54f086e8135"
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
