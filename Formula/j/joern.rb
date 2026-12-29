class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.722.tar.gz"
  sha256 "9912011eeeb2db9d709ca56941bf392474ad5b40d69069583106beb409f3d899"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fbea15f0e1f6ec5fcee269bc04de2ba9ca2247fcbf56ed8bb0f8026f499c7f47"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1fcbab7dc9452ba5a69e2b90877036dce63a057dec72fc525c47f588ec2e4470"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "782e8eba3c49d7eb576439ef992a0db273faac5bcc7c3fbbd70f5914b704b449"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "69925b9d07718c683d1d47ae64ee1b5e32a79e5e591fa91eec5a95b5ca67769b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2653875753c09653265932180cf5970aec82748a0354a99b7b7dda15df87b44a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5b265befa09b4915ba1051b2bed1febbf8296ea0c8f7e623f0d050d787592b02"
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
