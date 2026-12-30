class GphotosUploaderCli < Formula
  desc "Command-line tool to mass upload media folders to Google Photos"
  homepage "https://gphotosuploader.github.io/gphotos-uploader-cli/"
  url "https://github.com/gphotosuploader/gphotos-uploader-cli/archive/refs/tags/v6.0.1.tar.gz"
  sha256 "f9ea15a89d42751e127073e8f6b2628be4718059381495b91a58bd9bf561b848"
  license "MIT"

  bottle do
    manifest_sha256 "b2b4392538d5adf49ca6b7e6d470f7cc4d58f9121cdf067c19046bdfc616d14e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3907df2e51070935f56245fea8c709a1666cfb3c94aff86a3db03f13548fa617"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d1e35f6ea5b30305c1b5ec23dfa77fb7f8a7ddd527f5144150d341f82e6ac7b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5885db1e775d73cd8c2f5498feeaa2075b3dd27d5717ec8d65b5deda3e9955a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db4001b438c14f595b4665528acb0d4c087e55c997698e25fbc365678fc932fb"
    sha256 cellar: :any,                 x86_64_linux:      "7446c7d9dd2926095ded76befd8499c7e1130b2748f044d8c28ed5e9316bf275"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/gphotosuploader/gphotos-uploader-cli/v6/version.versionString=#{version}]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"gphotos-uploader-cli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gphotos-uploader-cli version 2>&1")

    system bin/"gphotos-uploader-cli", "init", "--config", testpath
    assert_path_exists testpath/"config.hjson"
  end
end
