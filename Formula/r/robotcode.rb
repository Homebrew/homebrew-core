class Robotcode < Formula
  include Language::Python::Virtualenv

  desc "Ultimate Robot Framework Toolset"
  homepage "https://robotcode.io"
  url "https://files.pythonhosted.org/packages/d0/c4/25dcfd4b00649dec8fa7a09bf718024fda65a8aee98dc6bb7f2293ae9e13/robotcode-2.9.0.tar.gz"
  sha256 "e74cbc74eab09648b08c7d052f210be9c17ba0e2f85b7acd52e67ea155cb34d4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "fc44de9e78bc58e0341161c9fa9763e6fd1a0bfcf29624d54a225aa8d0260cd5"
    sha256 cellar: :any, arm64_golden_gate: "864d89c61703684d9eb00429718db30c2452fdebafcb32d39b795d8b2c4ea956"
    sha256 cellar: :any, arm64_tahoe:       "e3ed4bc23b39e3a07b3d045982eb310fdac29c2284597ed4085d21b32fb13796"
    sha256 cellar: :any, arm64_sequoia:     "21893b4e377295606e8d378efa26d948eb72586301920836b3a91d0ba0d69b3b"
    sha256 cellar: :any, arm64_linux:       "7fdbd0d28939196fb0df3152f293ddf6892d3fa4e95281bc699c5c5e0d2280b0"
    sha256 cellar: :any, x86_64_linux:      "33f942e1e621b563ff4d2f6321f0eee054b765a15091aaba548f5cb1e1a32ea6"
  end

  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name:     "robotcode[all]",
                exclude_packages: "pydantic"

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "docutils" do
    url "https://files.pythonhosted.org/packages/aa/ff/f2b6db8d41a56842f480de6ee43f5112f5b40981d99327d3733731b1c376/docutils-0.23.1.tar.gz"
    sha256 "8a83ac8810e41228b6f20e96a183abd2460a1757f78e2603e3d4b31fe7d29622"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "msgpack" do
    url "https://files.pythonhosted.org/packages/cc/52/1ec7ead2c7528bf3d1db73e886fa4df10f9e6f0eb7854a448b7090cfcef7/msgpack-1.2.4.tar.gz"
    sha256 "475c44e12f2a5de766a8448783f149c9b33f3f49b88953c6cd739a77d93c732c"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "robotcode-analyze" do
    url "https://files.pythonhosted.org/packages/d0/ef/f1014c975188693ca6580289911a6f50bc876e74cb7c10ff919f5495e8b5/robotcode_analyze-2.9.0.tar.gz"
    sha256 "182eca4e4516f6145cf2044cdf025d5f852f1aa540d55499c1e5559d0fdee0a6"
  end

  resource "robotcode-core" do
    url "https://files.pythonhosted.org/packages/b0/06/7d0a29e0c5635d2fb160420cc1509df8a6fbf1953953632435afb8115a65/robotcode_core-2.9.0.tar.gz"
    sha256 "15feb3a6703ad60d1e2c231084ff244208c43100971e4c29865036fafab215d2"
  end

  resource "robotcode-debugger" do
    url "https://files.pythonhosted.org/packages/bb/fa/5f096825db6e4122bd8b7383350437f554a03f7ffdaadac784f0fc96bc22/robotcode_debugger-2.9.0.tar.gz"
    sha256 "805896fddcba11da6254f96d8163f33e7544882c800569f8e9b337c35035250f"
  end

  resource "robotcode-jsonrpc2" do
    url "https://files.pythonhosted.org/packages/c0/c4/8bef5b96cab7f1d0d1db353791bcafb6abb6ad631759150c609cf8874a40/robotcode_jsonrpc2-2.9.0.tar.gz"
    sha256 "9445ab61348db5c5d41c844eb181161bf2a73b8bf982e8fd430ebf61b74d67e3"
  end

  resource "robotcode-language-server" do
    url "https://files.pythonhosted.org/packages/88/33/8c500ba9501be0df6ef0ed81450fd17e49178d1f51cba193e8ab33d901b3/robotcode_language_server-2.9.0.tar.gz"
    sha256 "e2b3cfab87c320bd13a49d585771613959c047c917c1ca9c17e3b45065d24a37"
  end

  resource "robotcode-modifiers" do
    url "https://files.pythonhosted.org/packages/b7/07/97fb1bfa26bd1b8142a1da73353d6efc4979ad7646f8109b8ca9f8463e1a/robotcode_modifiers-2.9.0.tar.gz"
    sha256 "ad7d5b5bd083932b289f27c66624f334380c95ac6d94ac33b41e463aa196bd83"
  end

  resource "robotcode-plugin" do
    url "https://files.pythonhosted.org/packages/4b/db/31f758d45a729f0b4dadfad8dde57b46dc4f44ec49bb82222c6d19670b9a/robotcode_plugin-2.9.0.tar.gz"
    sha256 "64e5f87abafb00b1f0a6ab43be8d79ee7efbeac472f2cdf810c02b1d1ea50394"
  end

  resource "robotcode-repl" do
    url "https://files.pythonhosted.org/packages/5f/25/2fb784698782acb667dfbd4df480a40507acc8f84668360f9240e94084e7/robotcode_repl-2.9.0.tar.gz"
    sha256 "075a252a7cc29e83eb954b9c175ae0e33ddaa4cc7d90d4b1af355af711dd4a3b"
  end

  resource "robotcode-repl-server" do
    url "https://files.pythonhosted.org/packages/1f/ec/d67acfb86fcc737f2c74487cddd3e87201876a04c1d3315c1c5694f3414e/robotcode_repl_server-2.9.0.tar.gz"
    sha256 "2258e26e9a4d98574ab721b116933d03e4554c51164cc8875420b79718e957a7"
  end

  resource "robotcode-robot" do
    url "https://files.pythonhosted.org/packages/27/5b/708dc8dc21c03ed8fc0938f824a2dc747cfb2a3dc1709bcbc8c9ab414f19/robotcode_robot-2.9.0.tar.gz"
    sha256 "3cc8c0843ad9813aa10bb8be40179c2a52a69c0191a77acad152b7a4cb88f4e8"
  end

  resource "robotcode-runner" do
    url "https://files.pythonhosted.org/packages/b8/15/1c30ff9de4b54030fff69547c4ca4070c219e5a8dbc9cf67f0700ce5d1a1/robotcode_runner-2.9.0.tar.gz"
    sha256 "e4552c0784f362361db1c209a3fb1a6b0a2ddf6c432114abd19614cef284f026"
  end

  resource "robotframework" do
    url "https://files.pythonhosted.org/packages/99/82/c7e3f8acb173c63e17cbdffdadf95a55520c0139cc548ce9ac963424361b/robotframework-7.5.1.tar.gz"
    sha256 "00f63dc7b0477a137f8a9c1f2e14db8084a4d187a76f3fec6c2567875c32b932"
  end

  resource "robotframework-robocop" do
    url "https://files.pythonhosted.org/packages/40/fa/f52808896a677fb803c209da1d13690d7c7427322d7f7a13e4a75ccb6261/robotframework_robocop-9.5.1.tar.gz"
    sha256 "339e2ec04532bb3df6be8da9daa2f0be658392ee387f9389567c8149aa486ff4"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/f4/8f/4583099c74623e04610d9df01ff58a9217935e88fdbd4b14167ebe99c134/typer-0.29.3.tar.gz"
    sha256 "8189a53bb9684dc551e0b61e71904b323214884f2eb14bfe71aa859ae980d10a"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    require "open3"

    (testpath/"test.robot").write <<~ROBOT
      *** Test Cases ***
      Homebrew
          Should Be Equal    Homebrew    Homebrew
    ROBOT

    assert_match "1 test, 1 passed, 0 failed", shell_output("#{bin}/robotcode robot test.robot")

    initialize_request, shutdown_request, exit_notification = [
      {
        jsonrpc: "2.0", id: 1, method: "initialize",
        params: { rootUri: nil, capabilities: {} }
      },
      { jsonrpc: "2.0", id: 2, method: "shutdown" },
      { jsonrpc: "2.0", method: "exit" },
    ].map { |request| JSON.generate(request) }

    Open3.popen3(bin/"robotcode", "language-server", "--stdio") do |stdin, stdout, stderr, wait_thr|
      send_message = lambda do |request|
        stdin.write "Content-Length: #{request.bytesize}\r\n\r\n#{request}"
        stdin.flush
      end
      read_response = lambda do
        length = stdout.readline[/\d+/].to_i
        stdout.each_line.take_while { |line| line != "\r\n" }
        JSON.parse(stdout.read(length))
      end

      send_message.call(initialize_request)
      assert_kind_of Hash, read_response.call.dig("result", "capabilities")

      send_message.call(shutdown_request)
      read_response.call
      send_message.call(exit_notification)
      stdin.close
      assert wait_thr.value.success?, stderr.read
    end
  end
end
