# CUSTOMIZATION Instructions for Love Confession Web

## Customizing Text
To personalize the love confession webpage, you can modify the following variables in the `src/index.html` file:

- **toName**: Change the recipient's name.
- **fromName**: Change the sender's name.
- **lines**: Update the array with your own lines of confession.
- **letter**: Modify the letter content to express your feelings.

Example:
```javascript
const CONFIG = {
  toName: 'Your Beloved',
  fromName: 'Your Name',
  lines: [
    'Your first line of confession.',
    'Your second line of confession.',
    // Add more lines as needed
  ],
  letter: 'Your heartfelt letter goes here.'
};
```

## Changing Styles
To change the visual appearance of the webpage, you can edit the `src/styles/main.css` file. Here are some key areas you might want to customize:

- **Colors**: Modify the CSS variables defined at the top of the file to change the background and text colors.
- **Fonts**: Update the font-family property to use a different font.
- **Animations**: Adjust the animation durations and effects to create a unique experience.

## Adding Background Music
To add or change the background music:

1. Replace the existing `music.mp3` file in `src/assets/audio/` with your own audio file.
2. Ensure the new file is named `music.mp3` or update the reference in `src/index.html` accordingly.

## Updating Favicon
To change the favicon:

1. Replace the existing `favicon.ico` file in `src/assets/images/` with your own favicon file.
2. Ensure the new file is named `favicon.ico` or update the reference in `src/index.html` accordingly.

## Deployment
Once you have made your customizations, you can deploy your project to GitHub Pages or any other static hosting service. Make sure to follow the deployment instructions specific to the platform you choose.