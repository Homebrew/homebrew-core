class Fvm < Formula
  desc "Manage Flutter SDK versions per project"
  homepage "https://fvm.app"
  url "https://github.com/leoafarias/fvm/archive/refs/tags/4.4.0.tar.gz"
  sha256 "979d9267fc83abe5417f96707af81c13193db44b4b84596d5ee347e846ebf421"
  license "MIT"

  bottle do
    manifest_sha256 "3b52b9a2fb654bcc7b3a2a4cd95ec856f1317fb7428cc8bf7a9d5ceeed0fe7d6"
    sha256 cellar: :any,                 arm64_golden_gate: "90ace10ba3d55fcb079a222dc4a92be64d4f4656dfbf375138e6dc2e99a703f8"
    sha256 cellar: :any,                 arm64_tahoe:       "61be051be994014d13a80b64b6657414229a77f9fa6459494bed37a8dc7950fb"
    sha256 cellar: :any,                 arm64_sequoia:     "fe44cda20a82ea780706477b92824347522f10904d0a2076af8a2a8ef41ccac6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4d742be5593d30f84377afbadb8fc5f5900bf0627ae347b4c8ac3a95f222c117"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e8788d06ad48580be2b1882aceb94f985d031d52c8222e8f475bca103da1524b"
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
