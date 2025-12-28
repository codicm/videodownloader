import React from 'react';

function QualitySelector({ selectedQuality, onQualityChange, qualityOptions }) {
  return (
    <div>
      <label className="block text-sm font-semibold text-gray-700 mb-3">
        Quality
      </label>
      <div className="grid grid-cols-2 gap-3">
        {qualityOptions.map((option) => (
          <button
            key={option.value}
            onClick={() => onQualityChange(option.value)}
            className={`p-3 rounded-lg font-semibold transition text-sm ${
              selectedQuality === option.value
                ? 'bg-indigo-600 text-white'
                : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
            }`}
          >
            {option.label}
          </button>
        ))}
      </div>
    </div>
  );
}

export default QualitySelector;
