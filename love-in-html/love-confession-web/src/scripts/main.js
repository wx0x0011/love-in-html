// This file contains the JavaScript code for the love confession web application.
// It handles user interactions, animations, and any dynamic behavior required for the love confession experience.

// ========= 配置 =========
const CONFIG = {
    toName: 'xxx',
    fromName: 'xxx',
    lines: [
        '从遇见你的那天起，世界像被撒了粉红色的糖。',
        '和你在一起的每一分钟，都变得特别可爱。',
        '我想把好看的日落、好吃的甜点、好玩的地方…都和你一起分享。',
        '所以…',
        '你愿意和我在一起吗？'
    ],
    letter: `其实我准备了这一个星期，才鼓起勇气把这些话说给你听。\n\n这是我的第一次尝试。\n如果不行的话,那么很抱歉打扰你。\n\n— 来自喜欢你的 ${'你的名字'}`
};

document.addEventListener('DOMContentLoaded', () => {
    const yesBtn = document.getElementById('yesBtn');
    const noBtn = document.getElementById('noBtn');
    const success = document.getElementById('success');
    const musicBtn = document.getElementById('musicBtn');
    const bgm = document.getElementById('bgm');
    const title = document.getElementById('title');
    const subtitle = document.getElementById('subtitle');
    const writer = document.getElementById('typewriter');
    const letterText = document.getElementById('letterText');
    const heartsBg = document.getElementById('heartsBg');
    let musicReady = false;

    // ========= 初始化文本 =========
    title.textContent = `${CONFIG.toName}，你好呀 👋`;
    subtitle.textContent = `这里有一封来自 ${CONFIG.fromName} 的小情书`;
    letterText.textContent = CONFIG.letter;

    // ========= 打字机效果 =========
    const speed = 28; // 每字符毫秒
    
    async function typeLines(lines) {
        writer.innerHTML = '';
        for (let i = 0; i < lines.length; i++) {
            await typeOne(lines[i]);
            if (i < lines.length - 1) {
                writer.appendChild(document.createElement('br'));
            }
        }
        // 添加光标
        const cursor = document.createElement('span');
        cursor.className = 'cursor';
        writer.appendChild(cursor);
    }

    function sleep(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }

    async function typeOne(text) {
        for (let i = 0; i < text.length; i++) {
            writer.append(text[i]);
            await sleep(speed + Math.random() * 40);
        }
        await sleep(400);
    }

    // ========= 浪漫背景小心心 =========
    function spawnBgHeart() {
        const h = document.createElement('div');
        h.className = 'bg-heart';
        const x = Math.random() * 100; // vw
        const delay = Math.random() * 5;
        const s = 0.6 + Math.random() * 0.9;
        h.style.left = x + 'vw';
        h.style.top = '110vh';
        h.style.setProperty('--x', '0');
        h.style.setProperty('--y', '0');
        h.style.setProperty('--s', s);
        const dur = 14 + Math.random() * 10;
        h.style.animation = `floatUp ${dur}s linear ${delay}s forwards`;
        heartsBg.appendChild(h);
        setTimeout(() => h.remove(), (dur + delay) * 1000);
    }

    // Function to handle the "Yes" button click
    yesBtn.addEventListener('click', (e) => {
        burstHearts(e.clientX, e.clientY);
        success.classList.add('show');
        setTimeout(() => success.classList.remove('show'), 3500);
    });

    // Function to handle the "No" button hover - 调皮地躲开
    noBtn.addEventListener('mouseenter', () => {
        const card = document.getElementById('card');
        const rect = card.getBoundingClientRect();
        const bw = noBtn.offsetWidth;
        const bh = noBtn.offsetHeight;
        const pad = 8;
        const x = Math.random() * (rect.width - bw - pad * 2) + rect.left + pad;
        const y = Math.random() * (rect.height - bh - pad * 2 - 80) + rect.top + 80; // 避开顶部
        noBtn.style.position = 'fixed';
        noBtn.style.left = `${x}px`;
        noBtn.style.top = `${y}px`;
    });

    // Function to handle background music
    async function tryLoadMusic() {
        try {
            await bgm.play();
            bgm.pause();
            musicReady = true;
        } catch (e) {
            musicReady = true; // Music can be played but needs user interaction
        }
    }

    musicBtn.addEventListener('click', async () => {
        if (!musicReady) return;
        if (bgm.paused) {
            try {
                await bgm.play();
                musicBtn.textContent = '♪ 暂停';
            } catch (e) {
                alert('无法播放音乐，请确保与页面同目录存在 music.mp3');
            }
        } else {
            bgm.pause();
            musicBtn.textContent = '♪ 音乐';
        }
    });

    // Function to create burst hearts effect
    function burstHearts(cx, cy) {
        const N = 80;
        for (let i = 0; i < N; i++) {
            const h = document.createElement('div');
            h.className = 'burst-heart';
            h.style.left = `${cx}px`;
            h.style.top = `${cy}px`;
            const angle = Math.random() * Math.PI * 2;
            const dist = Math.random() * 200 + 40;
            const dx = Math.cos(angle) * dist;
            const dy = Math.sin(angle) * dist;
            const dur = Math.random() * 700 + 700;
            const scale = Math.random() * 0.8 + 0.6;
            h.style.transition = `transform ${dur}ms cubic-bezier(.2,.6,.2,1), opacity ${dur}ms linear`;
            document.body.appendChild(h);
            requestAnimationFrame(() => {
                h.style.transform = `translate(calc(-50% + ${dx}px), calc(-50% + ${dy}px)) rotate(45deg) scale(${scale})`;
                h.style.opacity = 0;
            });
            setTimeout(() => h.remove(), dur + 50);
        }
    }

    // ========= 启动所有效果 =========
    // Initialize music loading
    tryLoadMusic();
    
    // 启动打字机效果
    typeLines(CONFIG.lines);
    
    // 启动背景心形动画
    setInterval(spawnBgHeart, 600);
    for (let i = 0; i < 10; i++) {
        setTimeout(spawnBgHeart, i * 300);
    }
});