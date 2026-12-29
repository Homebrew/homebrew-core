class Officecli < Formula
  desc "Read, edit, and automate Office documents (.docx, .xlsx, .pptx)"
  homepage "https://github.com/iOfficeAI/OfficeCLI"
  url "https://github.com/iOfficeAI/OfficeCLI/archive/refs/tags/v1.0.169.tar.gz"
  sha256 "60019c2e421dc53fb2e5d7ec24791272847a0d04addc155be553d5b662eec874"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "39740e36d8ea1ffa12121723c857f122c9dbac98441832b39f01a085409f9880"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "880c572bceac3b68db2e98806d58603713011fc7c3ebe45a557687f698862681"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f6dcd809edd8d825e7e1d89936a2eaed508865ec8f3089e03b5d3af88f505a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40e2c7a4fc8e5c538886fbdd9bad9cafc28e24671f5a62ab1e21512248fcd81c"
    sha256 cellar: :any,                 arm64_linux:       "4e96007dc40980e3e3e4e91643009bab36af917ba36f19f6978bd08e82d167e8"
    sha256 cellar: :any,                 x86_64_linux:      "e78ee6da2cb59669145d52da25674f265a5bf24f03b1062a9ecc1e8aa89cc9a5"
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
