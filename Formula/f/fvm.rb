class Fvm < Formula
  desc "Manage Flutter SDK versions per project"
  homepage "https://fvm.app"
  url "https://github.com/leoafarias/fvm/archive/refs/tags/4.4.1.tar.gz"
  sha256 "5484b40e0558bffccea096b755c19486a05cf86f093713e329c2b1fb2ca385eb"
  license "MIT"

  bottle do
    manifest_sha256 "a2de1c96fe54786bb1fae5c7a3ddfbd8b44482c2647ca8ffa459b9e994b9649b"
    sha256 cellar: :any,                 arm64_golden_gate: "9c0ddb47a973b066afa4fba027905e0a7883ced1b57025afd64862a3ef2f5bc4"
    sha256 cellar: :any,                 arm64_tahoe:       "a9d1779a8bada520e5d470ef25fc67d545436e8dabacc7e6144db193ecabf2dd"
    sha256 cellar: :any,                 arm64_sequoia:     "a71ea67e106f0deb0bba412dc21141d668e3e5c08c02eef11b524355067a2c91"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "303fe3b7b9852a486eaa538012a50501a7d71356cca719624473c51db8c51f15"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "03e0ba14cbaceb39974f6c7c9e52be5f906db3d56abb53a9d855a6665df66ec0"
  end

  depends_on "dart-sdk" => :build
  depends_on "dartaotruntime"

  deny_network_access!

  def fetch
    ENV["PUB_ENVIRONMENT"] = "homebrew:fvm"
    ENV["DART_SUPPRESS_ANALYTICS"] = "true"

    system "dart", "pub", "get"
  end

  def install
    ENV["DART_SUPPRESS_ANALYTICS"] = "true"

    system "dart", "compile", "aot-snapshot", "--output", "fvm.aot", "bin/main.dart"
    libexec.install "fvm.aot"

    (bin/"fvm").write <<~BASH
      #!/bin/bash
      exec "#{formula_opt_bin("dartaotruntime")}/dartaotruntime" "#{libexec}/fvm.aot" "$@"
    BASH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fvm --version")

    output = shell_output("#{bin}/fvm api context --compress")
    context = JSON.parse(output).fetch("context")
    assert_equal version.to_s, context.fetch("fvmVersion")
    assert_equal testpath.to_s, context.fetch("workingDirectory")

    assert_match "No SDKs have been installed yet.", shell_output("#{bin}/fvm list")
  end
end
