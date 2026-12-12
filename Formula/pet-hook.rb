class PetHook < Formula
  desc "Claude Code / Codex / Antigravity 会话状态钩子，供 cchud 与桌宠读取"
  homepage "https://github.com/x-wink/cchud"
  version "0.3.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/x-wink/cchud/releases/download/pet-hook-v0.3.0/pet-hook-macos-arm64"
      sha256 "c929484658f5efad3fe0a10f8c754a3c6f28a5df3b152e71a98cc03e59242daf"
    end
    on_intel do
      url "https://github.com/x-wink/cchud/releases/download/pet-hook-v0.3.0/pet-hook-macos-x86_64"
      sha256 "d80a24c0bc957366b8c78cec88d6ca63461df791538636758082d73c73057eb2"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/x-wink/cchud/releases/download/pet-hook-v0.3.0/pet-hook-linux-x86_64"
      sha256 "ff2b7e0f48225f7d043907bc002b87a68dc0d079520306fb6d828d301cf46747"
    end
  end

  livecheck do
    url :stable
    regex(/^pet-hook-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  def install
    bin.install Dir["pet-hook-*"].first => "pet-hook"
  end

  def caveats
    <<~EOS
      把九个事件的钩子写进 Claude Code 的 settings.json(写前备份 .bak):
        pet-hook setup
      Codex 接入:pet-hook setup --client codex;Antigravity 接入:pet-hook setup --client antigravity;三端同时:pet-hook setup --client all
      Codex 新增钩子需在 /hooks 审查并信任。
      预览加 --dry-run;卸载加 --uninstall(与 --client 一起使用)。
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pet-hook --version")
    (testpath/"settings.json").write("{}")
    system bin/"pet-hook", "setup", "--settings", testpath/"settings.json"
    assert_match "pet-hook", (testpath/"settings.json").read
    system bin/"pet-hook", "setup", "--client", "codex", "--settings", testpath/"hooks.json"
    assert_match "PermissionRequest", (testpath/"hooks.json").read
    assert_match "--client codex", (testpath/"hooks.json").read
    system bin/"pet-hook", "setup", "--client", "antigravity", "--settings", testpath/"agy-hooks.json"
    assert_match "pet-hook", (testpath/"agy-hooks.json").read
    assert_match "--client antigravity", (testpath/"agy-hooks.json").read
  end
end
