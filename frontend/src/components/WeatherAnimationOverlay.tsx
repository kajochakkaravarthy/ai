import React from 'react';

interface WeatherAnimationProps {
  condition: string | null;
}

const PRECOMPUTED_DROPS = [
  { left: 10, top: -4, width: 1.5, height: 16, duration: 0.52, delay: 0.1 },
  { left: 22, top: -10, width: 2, height: 20, duration: 0.44, delay: 0.35 },
  { left: 34, top: -2, width: 1.5, height: 18, duration: 0.58, delay: 0.05 },
  { left: 46, top: -12, width: 2, height: 22, duration: 0.48, delay: 0.25 },
  { left: 58, top: -6, width: 1.5, height: 17, duration: 0.54, delay: 0.4 },
  { left: 70, top: -8, width: 2, height: 21, duration: 0.46, delay: 0.15 },
  { left: 82, top: -1, width: 1.5, height: 15, duration: 0.56, delay: 0.3 },
  { left: 92, top: -10, width: 2, height: 19, duration: 0.5, delay: 0.45 },
  { left: 16, top: -8, width: 1.5, height: 17, duration: 0.47, delay: 0.2 },
  { left: 28, top: -3, width: 2, height: 22, duration: 0.53, delay: 0.38 },
  { left: 40, top: -11, width: 1.5, height: 16, duration: 0.45, delay: 0.12 },
  { left: 52, top: -5, width: 2, height: 20, duration: 0.51, delay: 0.42 },
  { left: 64, top: -9, width: 1.5, height: 18, duration: 0.49, delay: 0.08 },
  { left: 76, top: -3, width: 2, height: 21, duration: 0.55, delay: 0.28 },
  { left: 88, top: -7, width: 1.5, height: 16, duration: 0.43, delay: 0.48 },
  { left: 25, top: -6, width: 2, height: 18, duration: 0.5, delay: 0.22 },
  { left: 60, top: -10, width: 1.5, height: 19, duration: 0.46, delay: 0.32 },
  { left: 78, top: -4, width: 2, height: 17, duration: 0.52, delay: 0.18 },
];

const PRECOMPUTED_SNOWFLAKES = [
  { left: 12, top: -4, size: 3.5, duration: 2.8, delay: 0.2 },
  { left: 28, top: -8, size: 4.5, duration: 3.2, delay: 0.8 },
  { left: 44, top: -2, size: 3, duration: 2.6, delay: 1.4 },
  { left: 60, top: -10, size: 4, duration: 3.4, delay: 0.5 },
  { left: 75, top: -3, size: 3.5, duration: 2.9, delay: 1.1 },
  { left: 88, top: -7, size: 4.5, duration: 3.1, delay: 1.7 },
  { left: 20, top: -5, size: 3, duration: 2.7, delay: 1.9 },
  { left: 36, top: -9, size: 4, duration: 3.3, delay: 0.4 },
  { left: 52, top: -3, size: 3.5, duration: 2.5, delay: 1.3 },
  { left: 68, top: -7, size: 4.5, duration: 3.0, delay: 0.7 },
  { left: 84, top: -4, size: 3, duration: 3.5, delay: 1.6 },
];

export function WeatherAnimationOverlay({ condition }: WeatherAnimationProps) {
  if (!condition) return null;

  const isRaining = condition.includes('Rain') || condition.includes('Drizzle');
  const isThunderstorm = condition.includes('Thunderstorm');
  const isSnowing = condition.includes('Snow');

  if (!isRaining && !isThunderstorm && !isSnowing) return null;

  let intensity = 0.65;
  if (condition.includes('Drizzle')) intensity = 0.45;
  if (condition.includes('Rain')) intensity = 0.75;
  if (isSnowing) intensity = 0.85;
  if (isThunderstorm) intensity = 1.0;

  return (
    <div 
      className="absolute inset-0 pointer-events-none z-[300]"
      style={{
        WebkitMaskImage: 'radial-gradient(circle at 50% 45%, black 25%, transparent 70%)',
        maskImage: 'radial-gradient(circle at 50% 45%, black 25%, transparent 70%)',
        opacity: intensity
      }}
    >
      {/* Rain Effect */}
      {(isRaining || isThunderstorm) && (
        <div className="absolute inset-0 weather-rain flex items-center justify-center">
          <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_center,_rgba(15,23,42,0.6)_0%,_rgba(15,23,42,0)_70%)] rounded-full mix-blend-multiply" />
          {PRECOMPUTED_DROPS.map((drop, i) => (
            <div 
              key={i} 
              className="weather-drop"
              style={{
                left: `${drop.left}%`,
                top: `${drop.top}px`,
                width: `${drop.width}px`,
                height: `${drop.height}px`,
                animationDuration: `${drop.duration}s`,
                animationDelay: `${drop.delay}s`
              }}
            />
          ))}
        </div>
      )}

      {/* Lightning Effect */}
      {isThunderstorm && (
        <div className="absolute inset-0 weather-lightning rounded-full opacity-0 mix-blend-screen pointer-events-none" />
      )}

      {/* Snow Effect */}
      {isSnowing && (
        <div className="absolute inset-0 weather-snow">
          {PRECOMPUTED_SNOWFLAKES.map((flake, i) => (
            <div 
              key={i} 
              className="weather-flake"
              style={{
                left: `${flake.left}%`,
                top: `${flake.top}px`,
                width: `${flake.size}px`,
                height: `${flake.size}px`,
                animationDuration: `${flake.duration}s`,
                animationDelay: `${flake.delay}s`
              }}
            />
          ))}
        </div>
      )}
    </div>
  );
}
