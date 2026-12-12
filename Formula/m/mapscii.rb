class Mapscii < Formula
  desc "Whole World In Your Console"
  homepage "https://github.com/rastapasta/mapscii"
  url "https://registry.npmjs.org/mapscii/-/mapscii-0.3.1.tgz"
  sha256 "21f18b687975f1decef998664ef6d292cf2379d9e4308a5b4cbb66af240341b3"
  license "MIT"

  bottle do
    manifest_sha256 "4bd4e7f713cd9a2f4363f3cbaad4d79cdd87953de26a6188073d6e79cbf5eafd"
    sha256 cellar: :any_skip_relocation, all: "5f4eaa8d74d98faad1c1423bb6f7c54efe68e47cd932192fdea23cca28cfb831"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output_log = testpath/"output.log"
    with_test_process(bin/"mapscii", [:out, :err] => output_log.to_s) do
      sleep 5
      assert_match "Failed to start MapSCII", output_log.read
    end
  end
end
