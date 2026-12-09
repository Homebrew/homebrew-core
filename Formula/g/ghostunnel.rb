class Ghostunnel < Formula
  desc "Simple SSL/TLS proxy with mutual authentication"
  homepage "https://ghostunnel.dev/"
  url "https://github.com/ghostunnel/ghostunnel/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "10689c101dcbfc2acafac87754aa3fabfdc10ae68db97689826690ce4396b391"
  license "Apache-2.0"
  head "https://github.com/ghostunnel/ghostunnel.git", branch: "master"

  bottle do
    manifest_sha256 "bdd64b4acc3553c4a917165ca2c5d85d2f24009c5820f3ef9fb7e2a218e94c3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c37637c761e4b9558f44fd309b883af3b192e91fb112579f4b422e6725cb3df6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f481ca7fc51300a636e77d26fb3965a143cbc47263db11e9ff4c175629253b93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68ffb175c7145cb6213168f6a5e465104b0f3dd574396546fe6930e4a533a23c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b84c2f275a9a1d90cc0fba82d6d68ea090d3632b34be0e862703a9237ec6a59"
    sha256 cellar: :any,                 x86_64_linux:      "2d1d2cb46b86513afbecc8417effc96001b9c7d32c138c470e9c6148904b5f72"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"ghostunnel", shell_parameter_format: "--completion-script-",
                                                           shells:                 [:bash, :zsh])
  end

  test do
    port = free_port
    args = %W[
      --listen=localhost:#{port}
      --target=localhost:4
      --disable-authentication
      --shutdown-timeout=1s
      --connect-timeout=1s
    ]
    with_test_process(bin/"ghostunnel", "client", *args) do
      sleep 1
      shell_output("curl -o /dev/null http://localhost:#{port}/", 56)
    end
  end
end
