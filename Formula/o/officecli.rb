class Officecli < Formula
  desc "Read, edit, and automate Office documents (.docx, .xlsx, .pptx)"
  homepage "https://github.com/iOfficeAI/OfficeCLI"
  url "https://github.com/iOfficeAI/OfficeCLI/archive/refs/tags/v1.0.169.tar.gz"
  sha256 "60019c2e421dc53fb2e5d7ec24791272847a0d04addc155be553d5b662eec874"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e5cef4e1181e2996ead80b782c270f45ed2c87e88fa1b5e81f29afe0a358f1f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bb7a8309284eb6d3bb8a4932b52cc9f2fc41fc60d1dbabbcb2c44eed81d27139"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1dfe2930b9e67bede2dfd5831c13c47ee96c5b1ed153575ff3bfcfceb6ada0bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d67073e88a43d695f2bb500cff284780d8dc89303939a170d992d673ba669b65"
    sha256 cellar: :any,                 arm64_linux:       "fcaa451e42ef9494c0559b4c694086fe9f4cc3f21a513217f80bdadd2e3dfa31"
    sha256 cellar: :any,                 x86_64_linux:      "9bd135b12625ba9415ab47b611f0763df1acffe9b2b89ce6ae8eb317fef74ca8"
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
