Class {
	#name : 'BaselineOfGt4Grug',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfGt4Grug',
	#package : 'BaselineOfGt4Grug'
}

{ #category : 'loading' }
BaselineOfGt4Grug class >> loadLepiter [
	IceRepository registry  
		detect: [ :aRepository |
			aRepository name = 'gt4grug' ]
		ifFound: [ :aRepository | 
			| defaultDatabase currentProperties |
			defaultDatabase := LeDatabasesRegistry defaultLogicalDatabase.
			currentProperties := defaultDatabase properties.
			currentProperties addRegisteredDirectory: aRepository repositoryDirectory / 'lepiter'.
			defaultDatabase reload ]
		ifNone: [
			self inform: 'Repository not found.' ]
]

{ #category : 'baseline' }
BaselineOfGt4Grug >> baseline: spec [
	<baseline>
		^ spec for: #common do: [
			spec package: 'Gt4Grug'
		]
]
