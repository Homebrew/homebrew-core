class Officecli < Formula
  desc "Read, edit, and automate Office documents (.docx, .xlsx, .pptx)"
  homepage "https://github.com/iOfficeAI/OfficeCLI"
  url "https://github.com/iOfficeAI/OfficeCLI/archive/refs/tags/v1.0.165.tar.gz"
  sha256 "48f2c90c02b0277fa0fb774a73fc9e58ad3218b2a4e27ecbfc51969b53bc2b89"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "471df365fce3267fb3496274a7f92fcf8f581b2a72044cb05f617279ce3587c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f95932efd3edfb1b2ef06191288268fadf6d38cb0f1d9c6256660e35be72f024"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f43f9ced48ece1a2d1548fca70024f666ff5790d548366b7edaab8bb0f1a00e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6c9250df21e1a2fae555d31eba50f8c89bb11595429d78d017d13a249602cf5"
    sha256 cellar: :any,                 arm64_linux:       "de0ec89f3f9f7c1e5d4d2d69972d82ec1b48d74a976ac426514f67c17b9bb768"
    sha256 cellar: :any,                 x86_64_linux:      "99329c497a017309d61d8685a5d90e6b83329ed2e72b83067d883afc8c37abee"
  end

  depends_on "dotnet@10"

  deny_network_access!

  def fetch
    system "dotnet", "restore", "src/officecli/officecli.csproj", "--use-current-runtime"
  end

  def install
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
    ENV["XDG_RUNTIME_DIR"] = buildpath

    dotnet = Formula["dotnet@10"]
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-restore
      --no-self-contained
      --use-current-runtime
      -p:PublishTrimmed=false
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
      -p:Version=#{version}
    ]
    system "dotnet", "publish", "src/officecli/officecli.csproj", *args
    bin.install_symlink libexec/"officecli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/officecli --version")
    system bin/"officecli", "create", "test.docx"
    assert_path_exists testpath/"test.docx"
    system bin/"officecli", "add", "test.docx", "/body", "--type", "paragraph", "--prop", "text=Hello from Homebrew"
    output = shell_output("#{bin}/officecli view test.docx text --json")
    assert_match "Hello from Homebrew", output
  end
end
